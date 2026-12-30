{ pkgs, ... }: {
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "nixos-vm";

  users.users.bingo.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ4SDLnUG3kKQmIPzS7s2ufK0+m5w6t1pGftQljrOmvO"
  ];

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # VM only. Activating a user-writable flake effectively grants root access.
  security.sudo.extraRules = [
    {
      runAs = "root";
      users = [ "bingo" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/nixos-rebuild switch --flake /home/bingo/Projects/nixos\\#nixos-vm";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # VirtIO GPU can stall on resume and leave Niri without an active output.
  systemd.sleep.settings.Sleep.AllowSuspend = false;

  programs.monique.enable = false;
  services.mihomo.enable = false;
  services.xremap.enable = false;

  # VM clipboard. The packaged XDG entry skips systemd autostart.
  services.spice-vdagentd.enable = true;
  systemd.user.services.spice-vdagent = {
    description = "SPICE session agent";
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig.ExecStart = "${pkgs.spice-vdagent}/bin/spice-vdagent --foreground";
  };
}
