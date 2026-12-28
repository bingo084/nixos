{
  config,
  lib,
  pkgs,
  ...
}: let
  lockDir = "${config.users.users.bingo.home}/.config/quickshell/lock";
  greeter = pkgs.writeShellApplication {
    name = "qs-greeter";
    runtimeInputs = with pkgs; [ brightnessctl coreutils gnugrep systemd ];
    text = ''
      export XDG_DATA_DIRS=${pkgs.morewaita-icon-theme}/share:/run/current-system/sw/share
      export QT_QPA_PLATFORM=wayland QT_WAYLAND_DISABLE_WINDOWDECORATION=1
      # Cage releases the VT before the user compositor takes over.
      if [[ -t 1 ]]; then printf '\033[H\033[2J'; fi
      exec systemd-cat -t qs-greeter ${lib.getExe pkgs.cage} -s -- ${lib.getExe pkgs.quickshell} -p ${lib.escapeShellArg "${lockDir}/greeter.qml"}
    '';
  };
in {
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = lib.getExe greeter;
      user = "greeter";
    };
  };

  # Quickshell and its QML files already have normal Git checkout permissions.
  home-manager.users.bingo = { lib, ... }: {
    home.activation.greeterAccess = lib.hm.dag.entryAfter [ "cloneRepositories" ] ''
      run mkdir -p "$HOME/.cache"
      run ${pkgs.acl}/bin/setfacl -m u:greeter:--x "$HOME" "$HOME/.cache" "$HOME/.config"
      for image in "$HOME/.face" "$HOME/.cache/wallpaper.jpg"; do
        [[ -f "$image" ]] || continue
        run ${pkgs.acl}/bin/setfacl -m u:greeter:r-- "$image"
      done
    '';
  };
}
