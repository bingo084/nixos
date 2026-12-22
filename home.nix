{ pkgs, ... }: {
  imports = [
    ./modules/home/fcitx5.nix
    ./modules/home/fish.nix
    ./modules/home/git-clone.nix
    ./modules/home/git.nix
    ./modules/home/kitty
    ./modules/home/niri
    ./modules/home/rime
    ./modules/home/starship.nix
    ./modules/home/yazi.nix
  ];

  home.stateVersion = "26.11";

  home.packages = [
    (pkgs.callPackage ./packages/mark-shot.nix {})
    pkgs.dust
    pkgs.wl-clipboard
  ];

  home.sessionVariables.MANPAGER = "bat -plman";

  home.gitClone.".config/nvim" = "https://github.com/bingo084/nvim-config.git";

  services.cliphist = {
    enable = true;
    extraOptions = [];
  };

  xdg.configFile."btop/themes/catppuccin_mocha.theme".source = let
    catppuccin = pkgs.catppuccin.override {
      themeList = [ "btop" ];
      variant = "mocha";
    };
  in "${catppuccin}/btop/catppuccin_mocha.theme";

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
      sideloadInitLua = true;
      extraPackages = with pkgs; [
        # Search
        fd
        ripgrep
        # Tree-sitter
        gcc
        tree-sitter
        # Nix
        alejandra
        nixd
        # WakaTime
        wakatime-cli
      ];
    };

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
  };
}
