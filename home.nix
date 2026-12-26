{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./modules/home/fcitx5.nix
    ./modules/home/fish.nix
    ./modules/home/git-clone.nix
    ./modules/home/git.nix
    ./modules/home/kitty
    ./modules/home/mark-shot
    ./modules/home/matugen
    ./modules/home/niri
    ./modules/home/rime
    ./modules/home/starship.nix
    ./modules/home/yazi.nix
  ];

  home.stateVersion = "26.11";

  home.packages = [
    pkgs.adwaita-icon-theme
    pkgs.brightnessctl
    pkgs.dust
    pkgs.google-chrome
    pkgs.gst-thumbnailers
    pkgs.mactahoe-icon-theme
    pkgs.nautilus
    pkgs.qml-niri
    pkgs.qt6.qtdeclarative
    pkgs.qt6.qtimageformats
    pkgs.wl-clipboard
  ];

  home.gitClone = {
    ".config/nvim" = "https://github.com/bingo084/nvim-config.git";
    ".config/quickshell" = "https://github.com/bingo084/quickshell-config.git";
  };

  home.sessionVariables.MANPAGER = "bat -plman";

  qt = {
    enable = true;
    platformTheme = {
      name = "qt6ct";
      package = pkgs.qt6Packages.qt6ct;
    };
    qt6ctSettings.Appearance.icon_theme = "MacTahoe-light";
  };

  services.cliphist = {
    enable = true;
    extraOptions = [];
  };

  services.udiskie = {
    enable = true;
    tray = "never";
  };

  systemd.user.services.quickshell = let
    tools = lib.makeBinPath (with pkgs; [
      cava
      pulseaudio
      qrencode
      (python3.withPackages (ps: [ ps.pygobject3 ]))
      wtype
    ]);
  in {
    Unit.PartOf = [ "graphical-session.target" ];
    Service.Environment = [
      "GI_TYPELIB_PATH=${pkgs.gdk-pixbuf}/lib/girepository-1.0"
      "PATH=/run/wrappers/bin:${config.home.profileDirectory}/bin:/run/current-system/sw/bin:${tools}"
    ];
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

    firefox = {
      enable = true;
      languagePacks = ["zh-CN"];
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

    quickshell = {
      enable = true;
      systemd.enable = true;
    };

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
  };
}
