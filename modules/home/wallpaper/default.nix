{
  lib,
  pkgs,
  ...
}: let
  session = [ "graphical-session.target" ];
  wallpaper = pkgs.writeShellApplication {
    name = "wallpaper";
    runtimeInputs = with pkgs; [ awww curl imagemagick jq systemd util-linux ];
    text = builtins.readFile ./wallpaper.sh;
  };
  unit = {
    After = session ++ [ "awww.service" "matugen.service" ];
    Wants = [ "awww.service" "matugen.service" ];
    PartOf = session;
  };
in {
  services.awww.enable = true;

  systemd.user.services = {
    wallpaper-switch = {
      Unit =
        unit
        // {
          Description = "Display the oldest queued wallpaper";
          OnSuccess = [ "wallpaper-refill.service" ];
        };
      Service = {
        Type = "oneshot";
        ExecStart = "${lib.getExe wallpaper} switch";
      };
    };

    wallpaper-refill = {
      Install.WantedBy = session;
      Unit = unit // { Description = "Initialize the wallpaper and refill the Wallhaven queue"; };
      Service = {
        Type = "oneshot";
        ExecStart = "${lib.getExe wallpaper} refill";
        Restart = "on-failure";
        RestartSec = "15s";
        RestartSteps = 4;
        RestartMaxDelaySec = "4min";
        TimeoutStartSec = "6min";
      };
    };
  };

  systemd.user.timers.wallpaper-switch = {
    Unit = {
      Description = "Rotate the wallpaper every 30 minutes";
      PartOf = session;
    };
    Timer = {
      OnActiveSec = "30min";
      OnUnitActiveSec = "30min";
    };
    Install.WantedBy = session;
  };
}
