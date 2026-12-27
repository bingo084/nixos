{
  lib,
  pkgs,
  ...
}: let
  session = [ "graphical-session.target" ];
  colors = pkgs.writeShellApplication {
    name = "matugen-colors";
    runtimeInputs = [ pkgs.dconf pkgs.matugen pkgs.util-linux ];
    text = ''
      key=/org/gnome/desktop/interface/color-scheme
      if [[ ''${1-} == --watch ]]; then
        dconf watch "$key" | while read -r line; do
          if [[ "$line" == "$key" ]]; then "$0"; fi
        done
        exit 0
      fi

      # Wallpaper and preference changes can arrive together.
      exec 9>"$XDG_RUNTIME_DIR/matugen-colors.lock"
      flock 9
      mode=light
      if [[ $(dconf read "$key") == "'prefer-dark'" ]]; then mode=dark; fi
      image="$HOME/.cache/wallpaper.jpg"
      if [[ -s "$image" ]] && matugen image "$image" --source-color-index 0 -m "$mode"; then
        exit 0
      fi
      matugen color hex '#4285f4' -m "$mode"
    '';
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
      qt6ct = {
        input_path = "${./qt6ct.conf}";
        output_path = "~/.config/qt6ct/qt6ct.conf";
      };
      quickshell = {
        input_path = "${./quickshell-colors.json}";
        output_path = "~/.config/quickshell/config/colors.json";
      };
    };
  };

  systemd.user.services = {
    # Generate colors once, after the local wallpaper has been selected.
    wallpaper-switch = {
      Unit.Before = [ "matugen.service" "quickshell.service" ];
      Service.ExecStartPost = lib.getExe colors;
    };

    quickshell.Unit = {
      Wants = [ "matugen.service" ];
      After = [ "matugen.service" ];
    };

    matugen = {
      Unit = {
        Description = "Follow the desktop color scheme with Matugen";
        After = session;
        PartOf = session;
      };
      Service = {
        ExecReload = lib.getExe colors;
        ExecStart = "${lib.getExe colors} --watch";
        Restart = "on-failure";
      };
    };
  };
}
