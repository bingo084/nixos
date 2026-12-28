{
  lib,
  pkgs,
  ...
}: let
  session = [ "graphical-session.target" ];
  switch = pkgs.writeShellApplication {
    name = "wallpaper-switch";
    runtimeInputs = with pkgs; [ acl awww findutils jq ];
    text = builtins.readFile ./switch.sh;
  };
  refill = pkgs.writeShellApplication {
    name = "wallpaper-refill";
    runtimeInputs = with pkgs; [ curl imagemagick jq systemd ];
    text = builtins.readFile ./refill.sh;
  };
in {
  services.awww.enable = true;

  systemd.user.services = {
    wallpaper-switch = {
      Unit = {
        Description = "Display the oldest queued wallpaper";
        After = session ++ [ "awww.service" ];
        Wants = [ "awww.service" ];
        PartOf = session;
        OnSuccess = [ "wallpaper-refill.service" ];
      };
      Install.WantedBy = session;
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe switch;
      };
    };

    wallpaper-refill = {
      Unit = {
        Description = "Refill the Wallhaven queue";
        PartOf = session;
      };
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe refill;
        TimeoutStartSec = "6min";
      };
    };
  };

  systemd.user.timers.wallpaper-switch = {
    Unit = {
      Description = "Rotate the wallpaper every 30 minutes";
      PartOf = session;
    };
    Timer.OnUnitActiveSec = "30min";
    Install.WantedBy = session;
  };
}
