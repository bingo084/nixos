{
  lib,
  pkgs,
  ...
}: let
  # Match rbw ssh-agent install for the default profile.
  mkSocket = name: path: {
    Socket = {
      DirectoryMode = "0700";
      FileDescriptorName = name;
      ListenStream = "%t/rbw/${path}";
      Service = "rbw-agent.service";
      SocketMode = "0600";
    };
    Install.WantedBy = [ "sockets.target" ];
  };
  socketUnits = [ "rbw-agent.socket" "rbw-agent-ssh.socket" ];
in {
  home.packages = [
    pkgs.rbw
    pkgs.rbw-pinentry
  ];

  systemd.user = {
    sessionVariables.SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/rbw/ssh-agent-socket";

    services.rbw-agent = {
      Unit = {
        Description = "Bitwarden and SSH agent for rbw";
        After = socketUnits;
        Wants = socketUnits;
      };
      Service.ExecStart = "${lib.getExe' pkgs.rbw "rbw-agent"} --service";
    };

    sockets = {
      rbw-agent = mkSocket "control" "socket";
      rbw-agent-ssh = mkSocket "ssh" "ssh-agent-socket";
    };
  };
}
