{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./modules/home/btop.nix
    ./modules/home/fcitx5.nix
    ./modules/home/fish.nix
    ./modules/home/git-clone.nix
    ./modules/home/git.nix
    ./modules/home/kitty
    ./modules/home/matugen
    ./modules/home/neovim
    ./modules/home/niri
    ./modules/home/quickshell
    ./modules/home/rbw.nix
    ./modules/home/rime
    ./modules/home/secrets
    ./modules/home/ssh
    ./modules/home/starship.nix
    ./modules/home/writable-config-file.nix
    ./modules/home/yazi.nix
  ];

  home.stateVersion = "26.11";

  home.packages = [
    pkgs.adwaita-icon-theme
    pkgs.android-tools
    pkgs.brightnessctl
    pkgs.clapper
    pkgs.dust
    pkgs.google-chrome
    pkgs.gst-thumbnailers
    pkgs.mactahoe-icon-theme
    pkgs.mark-shot
    pkgs.mission-center
    pkgs.nautilus
    pkgs.qq
    pkgs.splayer-next
    pkgs.telegram-desktop
    pkgs.wl-clipboard
  ];

  home.sessionVariables = {
    MANPAGER = "bat -plman";
    SUDO_ASKPASS = pkgs.writeShellScript "sudo-askpass" ''
      export GTK_IM_MODULE=gtk-im-context-simple
      exec ${pkgs.seahorse}/libexec/seahorse/ssh-askpass "$@"
    '';
  };

  xdg.writableConfigFile = {
    "mark-shot/config.toml".settings = {
      capture = {
        hide_own_windows = false;
        middle_click_action = "pin";
      };
      startup.selection_loupe = false;
      ui = {
        language = "chinese";
        theme = "system";
      };
    };

    "SPlayer-Next/app-data/config/settings.json" = {
      mode = "merge";
      settings = {
        cache.songCache.enabled = true;
        download.quality = "hi-res";
        hotkeys.globalEnabled = false;
        library.scanDirs = [ "${config.home.homeDirectory}/Music" ];
        player.autoPlay = true;
      };
    };
  };

  qt = {
    enable = true;
    platformTheme = {
      name = "qt6ct";
      package = pkgs.qt6Packages.qt6ct;
    };
    qt6ctSettings = {
      Appearance.icon_theme = "MacTahoe-light";
      Fonts.general = ''"Sarasa UI SC,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"'';
    };
  };

  services.cliphist = {
    enable = true;
    extraOptions = [];
  };

  services.udiskie = {
    enable = true;
    tray = "never";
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

    eza = {
      enable = true;
      icons = "auto";
    };

    firefox = {
      enable = true;
      languagePacks = [ "zh-CN" ];
    };

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
  };
}
