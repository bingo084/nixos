{ pkgs, ... }: {
  imports = [
    ./modules/home/fish.nix
    ./modules/home/git-clone.nix
    ./modules/home/git.nix
    ./modules/home/starship.nix
    ./modules/home/yazi.nix
  ];

  home.stateVersion = "26.11";

  home.packages = [ pkgs.dust ];

  home.sessionVariables.MANPAGER = "bat -plman";

  home.gitClone.".config/nvim" = "https://github.com/bingo084/nvim-config.git";

  xdg.configFile."btop/themes/catppuccin_mocha.theme".source = let
    catppuccin = pkgs.catppuccin.override {
      themeList = [ "btop" ];
      variant = "mocha";
    };
  in "${catppuccin}/btop/catppuccin_mocha.theme";

  wayland.windowManager.niri = {
    enable = true;
    # NixOS already provides the session units and desktop portal.
    systemd.enable = false;
    portalPackage = null;

    settings.binds = {
      "Mod+Shift+Slash".show-hotkey-overlay = {};
      "Mod+Return".spawn = [ "kitty" ];
      "Mod+W" = {
        _props.repeat = false;
        close-window = {};
      };
      "Mod+Ctrl+Shift+Q".quit = {};
    };
  };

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

    kitty.enable = true;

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
