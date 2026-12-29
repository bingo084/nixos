{
  lib,
  pkgs,
  ...
}: let
  session = [ "graphical-session.target" ];
  colors = pkgs.writeShellApplication {
    name = "matugen-colors";
    runtimeInputs = [ pkgs.dconf pkgs.matugen pkgs.util-linux ];
    text = builtins.readFile ./colors.sh;
  };
in {
  home.packages = [ pkgs.matugen ];

  xdg.configFile."matugen/config.toml".source = (pkgs.formats.toml {}).generate "matugen.toml" {
    config = {};
    templates = {
      niri = {
        input_path = "${./niri-colors.kdl}";
        output_path = "~/.config/niri/generated/colors.kdl";
      };
      quickshell = {
        input_path = "${./quickshell-colors.json}";
        output_path = "~/.config/quickshell/config/colors.json";
      };
    };
  };

  systemd.user.services = {
    quickshell.Unit = {
      After = [ "matugen.service" ];
      Wants = [ "matugen.service" ];
    };

    matugen = {
      Install.WantedBy = session;
      Unit = {
        Description = "Follow the desktop color scheme with Matugen";
        After = session;
        PartOf = session;
      };
      Service = {
        ExecReload = lib.getExe colors;
        ExecStartPre = "${lib.getExe colors} --ensure";
        ExecStart = "${lib.getExe colors} --watch";
        Restart = "on-failure";
      };
    };
  };
}
