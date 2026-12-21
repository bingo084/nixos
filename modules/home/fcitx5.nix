{ pkgs, ... }: {
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      addons = [ pkgs.fcitx5-rime ];
      systemd.enable = false; # Niri starts Fcitx5 via XDG autostart.
      waylandFrontend = true;

      settings = {
        globalOptions."Behavior/DisabledAddons" = {
          "0" = "clipboard";
          "1" = "quickphrase";
          "2" = "unicode";
        };

        inputMethod = {
          "Groups/0" = {
            "Default Layout" = "us";
            Name = "Default";
          };
          "Groups/0/Items/0".Name = "rime";
        };

        addons.rime.globalSection.InputState = "Program";
      };
    };
  };
}
