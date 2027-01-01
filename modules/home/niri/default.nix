{
  lib,
  pkgs,
  ...
}: let
  optionalInclude = path: {
    include._args = [ path ];
    include._props.optional = true;
  };

  windowRule = matches: rule: {
    window-rule =
      rule
      // {
        _children = map (props: { match._props = props; }) matches;
      };
  };
in {
  imports = [ ./bindings.nix ];

  home.packages = [ pkgs.apple-cursor ];

  systemd.user.targets.session-unlocked.Unit = {
    Description = "Desktop session unlocked for the first time";
    PartOf = [ "graphical-session.target" ];
  };

  wayland.windowManager.niri = {
    enable = true;
    # NixOS already provides the session units and desktop portal.
    systemd.enable = false;
    portalPackage = null;

    settings = {
      _children = [
        (optionalInclude "generated/monitors.kdl")
        (optionalInclude "generated/colors.kdl")

        { spawn-sh-at-startup = "qs --no-duplicate --path ~/.config/quickshell/lock/shell.qml && systemctl --user start session-unlocked.target"; }
        { spawn-sh-at-startup = "${lib.getExe' pkgs.gtk3 "gtk-launch"} \"$(xdg-settings get default-web-browser)\""; }
        { spawn-at-startup = [ "Telegram" ]; }

        (windowRule [] {
          background-effect.xray = false;
          clip-to-geometry = true;
          draw-border-with-background = false;
          geometry-corner-radius = 10;
        })

        (windowRule [
            { app-id = "(pavucontrol|blueman-manager)"; }
            { title = "(查看器|播放器|预览|图片|聊天记录|Media viewer|画中画)"; }
          ] {
            open-floating = true;
          })

        (windowRule [ { app-id = "org.telegram.desktop"; } ] {
          scroll-factor = 1.2;
        })
      ];

      cursor = {
        xcursor-size = 28;
        xcursor-theme = "macOS";
      };

      debug.honor-xdg-activation-with-invalid-serial = {};
      hotkey-overlay.skip-at-startup = {};

      input = {
        disable-power-key-handling = {};
        focus-follows-mouse._props.max-scroll-amount = "20%";
        keyboard.numlock = {};
        mouse.accel-profile = "flat";

        touchpad = {
          drag-lock = {};
          dwt = {};
          dwtp = {};
          natural-scroll = {};
          tap = {};
        };
      };

      layer-rule.background-effect.xray = false;

      layout = {
        always-center-single-column = {};
        default-column-width = {};
        focus-ring.width = 2;
        gaps = 6;
        shadow.on = {};

        tab-indicator = {
          corner-radius = 2;
          gap = 4;
          gaps-between-tabs = 3;
          width = 4;
        };
      };

      prefer-no-csd = {};
    };
  };
}
