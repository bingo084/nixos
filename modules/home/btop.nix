{ pkgs, ... }: {
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "catppuccin_mocha";
      vim_keys = true;
      save_config_on_exit = false;
    };
  };

  xdg.configFile."btop/themes/catppuccin_mocha.theme".source = let
    catppuccin = pkgs.catppuccin.override {
      themeList = [ "btop" ];
      variant = "mocha";
    };
  in "${catppuccin}/btop/catppuccin_mocha.theme";
}
