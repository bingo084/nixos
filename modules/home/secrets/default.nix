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
      if [[ ''${1:-} == --first-login ]]; then
        for target in ${lib.escapeShellArgs (builtins.attrNames config.home.secretFiles)}; do
          if [[ ! -f "$HOME/$target" ]]; then
            exec kitty --title "初始化密钥" ${pkgs.runtimeShell} -c '
              sync-secrets || read -r -p "初始化未完成，可运行 sync-secrets 重试。按回车关闭。"
            '
          fi
        done
        exit 0
      fi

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

    systemd.user.services.sync-secrets = {
      Unit = {
        Description = "Initialize missing secrets after session unlock";
        PartOf = [ "session-unlocked.target" ];
      };
      Service = {
        # An interactive Kitty window may stay open during setup.
        Type = "exec";
        ExecStart = "${lib.getExe syncSecrets} --first-login";
        RemainAfterExit = true;
      };
      Install.WantedBy = [ "session-unlocked.target" ];
    };

    # Activation can run before the first login. Never prompt there.
    home.activation.syncSecrets = lib.hm.dag.entryAfter [ "reloadSystemd" "writeBoundary" ] ''
      run ${lib.getExe syncSecrets} --activation || echo "Secrets not fully updated. Run sync-secrets to retry." >&2
    '';
  };
}
