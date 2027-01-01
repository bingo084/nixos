{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  clone = pkgs.writeShellApplication {
    name = "clone-mihomo";
    runtimeInputs = with pkgs; [
      coreutils
      git
      openssh
      rbw
    ];
    text = /* bash */ ''
      repo="$HOME/.config/mihomo"
      if [[ -e "$repo" || -L "$repo" ]]; then
        exit 0
      fi

      umask 077
      url=$(rbw get --field MihomoConfig Subscribe)
      IFS=/ read -r _ _ _ _ id _ <<< "$url"
      [[ $id =~ ^[[:xdigit:]]{32}$ ]] || { echo "Invalid MihomoConfig Gist URL" >&2; exit 1; }

      # Activation cannot prompt to confirm an unknown SSH host.
      if [[ ''${1:-} == --activation ]]; then
        export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o StrictHostKeyChecking=yes"
      fi
      export SSH_AUTH_SOCK="''${SSH_AUTH_SOCK:-/run/user/$(id -u)/rbw/ssh-agent-socket}"

      # Keep incomplete clones out of the way so a failed attempt can be retried.
      tmp=$(mktemp -d "$HOME/.config/.mihomo.XXXXXX")
      trap 'rm -rf "$tmp"' EXIT
      timeout 60s git clone --quiet "ssh://git@ssh.github.com:443/gist/$id.git" "$tmp"
      chmod 600 "$tmp/mihomo.yaml"
      mv -T "$tmp" "$repo"
      touch "$repo/.git/clone-complete"
    '';
  };
in
  lib.mkIf osConfig.services.mihomo.enable {
    home.afterSyncSecrets = ''
      ${lib.getExe clone} "$@"
    '';

    programs.fish.shellAbbrs.mrt = "sudo systemctl restart mihomo; journalctl -fu mihomo";
  }
