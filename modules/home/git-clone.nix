{
  config,
  lib,
  pkgs,
  ...
}: let
  clone = path: url: ''
    target=${lib.escapeShellArg "${config.home.homeDirectory}/${path}"}
    if [[ ! -e "$target" && ! -L "$target" ]]; then
      run timeout 30s ${pkgs.git}/bin/git clone -- ${lib.escapeShellArg url} "$target"
    fi
  '';
in {
  options.home.gitClone = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = {};
    description = "Git URLs keyed by paths relative to the home directory. Existing paths are left untouched.";
  };

  config.home.activation.cloneRepositories =
    lib.hm.dag.entryAfter [
      "writeBoundary"
      "installPackages"
      "onFilesChange"
      "reloadSystemd"
    ]
      (lib.concatMapAttrsStringSep "\n" clone config.home.gitClone);
}
