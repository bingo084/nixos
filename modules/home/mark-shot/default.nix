{
  config,
  lib,
  pkgs,
  ...
}: {
  home.packages = [ pkgs.mark-shot ];

  # Mark Shot requires a regular file. Keep GUI edits until the template changes.
  home.activation.markShot = lib.hm.dag.entryAfter [ "writeBoundary" ] /* bash */ ''
    template=${./config.toml}
    target=${lib.escapeShellArg "${config.xdg.configHome}/mark-shot/config.toml"}
    applied=${lib.escapeShellArg "${config.xdg.stateHome}/mark-shot/applied-template"}

    if [[ ! -f "$target" || ! "$applied" -ef "$template" ]]; then
      run install -Dm600 --backup=simple --suffix=.bak "$template" "$target"
      run mkdir -p "$(dirname "$applied")"
      run ln -sfn "$template" "$applied"
    fi
  '';
}
