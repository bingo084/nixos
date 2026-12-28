{ pkgs, ... }: {
  # VirtIO GPU can stall on resume and leave Niri without an active output.
  systemd.sleep.settings.Sleep.AllowSuspend = false;

  services.mihomo.enable = false;

  # VM clipboard. The packaged XDG entry skips systemd autostart.
  services.spice-vdagentd.enable = true;
  systemd.user.services.spice-vdagent = {
    description = "SPICE session agent";
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig.ExecStart = "${pkgs.spice-vdagent}/bin/spice-vdagent --foreground";
  };
}
