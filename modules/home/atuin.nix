{
  config,
  lib,
  pkgs,
  ...
}: let
  atuin = lib.getExe config.programs.atuin.package;
in {
  programs.atuin = {
    enable = true;
    settings = {
      daemon = {
        autostart = true;
        enabled = true;
      };
      enter_accept = true;
      inline_height = 25;
      keymap.emacs = {
        "alt-u" = "scroll-half-page-up";
        "alt-d" = "scroll-half-page-down";
      };
      show_help = false;
      show_tabs = false;
      threads.enabled = true;
    };
  };

  # Only interactive setup may prompt for a second factor.
  home.afterSyncSecrets = ''
    if [[ ''${1:-} != --activation && -t 0 ]]; then
      # Hub logins can be active without a legacy session file.
      if ${atuin} doctor | ${lib.getExe' pkgs.gnugrep "grep"} -F '"sync": null' >/dev/null; then
        username=$(rbw get --field username Atuin)
        password=$(rbw get --field password Atuin)
        key=$(rbw get --field 'atuin key' Atuin)
        if [[ -z "$username" || -z "$password" || -z "$key" ]]; then
          echo "Incomplete Atuin credentials in Bitwarden." >&2
          exit 1
        fi
        ATUIN_PASSWORD="$password" ATUIN_ENCRYPTION_KEY="$key" \
          ${atuin} login --username "$username"
      fi
    fi
  '';
}
