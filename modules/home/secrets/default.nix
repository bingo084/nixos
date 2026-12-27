{
  config,
  lib,
  pkgs,
  ...
}: let
  python = pkgs.python3.withPackages (ps: [ ps.jinja2 ]);
  manifest = pkgs.writeText "secret-templates.json" (builtins.toJSON config.home.secretFiles);
  syncSecrets = pkgs.writeShellApplication {
    name = "sync-secrets";
    runtimeInputs = [ pkgs.rbw ];
    text = ''
      ${python}/bin/python3 ${./render.py} ${manifest} "$@"
      ${config.home.afterSyncSecrets}
    '';
  };
in {
  options.home.afterSyncSecrets = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "Shell commands to run after a successful sync-secrets.";
  };

  options.home.secretFiles = lib.mkOption {
    type = lib.types.attrsOf lib.types.path;
    default = {};
    description = "Jinja templates keyed by destination relative to the home directory.";
  };

  config = lib.mkIf (config.home.secretFiles != {}) {
    home.packages = [ syncSecrets ];

    # Activation can run before the first login. Never prompt there.
    home.activation.syncSecrets = lib.hm.dag.entryAfter [ "reloadSystemd" "writeBoundary" ] ''
      run ${lib.getExe syncSecrets} --activation || echo "Secrets not fully updated. Run sync-secrets to retry." >&2
    '';
  };
}
