{
  config,
  lib,
  pkgs,
  ...
}: let
  file = lib.types.submodule {
    options = {
      settings = lib.mkOption {
        type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
        default = null;
        description = "Settings serialized according to the .json or .toml extension.";
      };

      text = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Initial contents of the writable configuration file.";
      };

      mode = lib.mkOption {
        type = lib.types.enum [ "replace" "merge" ];
        default = "replace";
        description = "Replace the file or recursively merge JSON objects when the template changes.";
      };
    };
  };

  apply = path: cfg: let
    name = "writable-config-${cfg.mode}";
    template =
      if (cfg.text == null) == (cfg.settings == null) then
        throw "xdg.writableConfigFile.${path}: set exactly one of text or settings"
      else if cfg.mode == "merge" && !lib.hasSuffix ".json" path then
        throw "xdg.writableConfigFile.${path}: merge requires a JSON file"
      else if cfg.text != null then
        pkgs.writeText name cfg.text
      else if lib.hasSuffix ".json" path then
        (pkgs.formats.json {}).generate name cfg.settings
      else if lib.hasSuffix ".toml" path then
        (pkgs.formats.toml {}).generate name cfg.settings
      else
        throw "xdg.writableConfigFile.${path}: use text for this format";
  in
    /* bash */
    ''
      (
        target=${lib.escapeShellArg "${config.xdg.configHome}/${path}"}
        applied=${lib.escapeShellArg "${config.xdg.stateHome}/writable-config/${path}"}
        template=${template}
        if [[ -f "$target" && "$applied" -ef "$template" ]]; then
          exit 0
        fi

        sourceFile=$template
        ${lib.optionalString (cfg.mode == "merge") ''
        if [[ -f "$target" ]]; then
          sourceFile=$(mktemp)
          trap 'rm -f "$sourceFile"' EXIT
          ${lib.getExe pkgs.jq} -es '
            if length == 2 and all(.[]; type == "object")
            then .[0] * .[1]
            else error("Expected two JSON objects")
            end
          ' "$target" "$template" > "$sourceFile" || exit 1
        fi
      ''}
        if ! ${pkgs.diffutils}/bin/cmp -s "$sourceFile" "$target"; then
          run install -Dm600 --backup=simple --suffix=.bak "$sourceFile" "$target"
        fi
        run mkdir -p "$(dirname "$applied")"
        run ln -sfn "$template" "$applied"
      )
    '';
in {
  options.xdg.writableConfigFile = lib.mkOption {
    type = lib.types.attrsOf file;
    default = {};
    description = "Writable files relative to XDG_CONFIG_HOME. Keep GUI edits between template changes.";
  };

  config.home.activation.writableConfigFile =
    lib.hm.dag.entryAfter [ "writeBoundary" ]
      (lib.concatMapAttrsStringSep "\n" apply config.xdg.writableConfigFile);
}
