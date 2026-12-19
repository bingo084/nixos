{ pkgs, ... }:

{
  imports = [
    ./modules/home/fish.nix
    ./modules/home/git.nix
    ./modules/home/starship.nix
    ./modules/home/yazi.nix
  ];

  home.stateVersion = "26.11";

  home.packages = [ pkgs.dust ];

  home.sessionVariables.MANPAGER = "bat -plman";

  xdg.configFile."btop/themes/catppuccin_mocha.theme".source =
    let
      catppuccin = pkgs.catppuccin.override {
        themeList = [ "btop" ];
        variant = "mocha";
      };
    in
    "${catppuccin}/btop/catppuccin_mocha.theme";

  programs = {
    atuin = {
      enable = true;
      settings = {
        inline_height = 25;
        show_help = false;
        show_tabs = false;
        enter_accept = true;
        keymap.emacs = {
          "alt-u" = "scroll-half-page-up";
          "alt-d" = "scroll-half-page-down";
        };
      };
    };

    bat = {
      enable = true;
      config = {
        theme = "Catppuccin Frappe";
        style = "numbers,changes";
      };
    };

    btop = {
      enable = true;
      settings = {
        color_theme = "catppuccin_mocha";
        vim_keys = true;
        save_config_on_exit = false;
      };
    };

    eza = {
      enable = true;
      icons = "auto";
    };

    neovim = {
      enable = true;
      defaultEditor = true;
      extraPackages = with pkgs; [
        alejandra
        nixd
      ];
    };

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
  };
}
