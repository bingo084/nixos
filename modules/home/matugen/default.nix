{ pkgs, ... }: {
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
}
