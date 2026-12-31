{
  config,
  importModules,
  pkgs,
  ...
}: {
  imports = importModules ./modules/home;

  home.stateVersion = "26.11";

  gtk = {
    enable = true;
    iconTheme = {
      name = "MoreWaita";
      package = pkgs.symlinkJoin {
        name = "morewaita-with-legacy";
        paths = [
          pkgs.morewaita-icon-theme
          pkgs.adwaita-icon-theme-legacy
        ];
      };
    };
  };

  home.secretFiles.".config/nix/nix.conf" = ./modules/home/nix.conf.tmpl;

  home.packages = [
    pkgs.android-tools
    pkgs.brightnessctl
    pkgs.clapper
    pkgs.dust
    pkgs.google-chrome
    pkgs.gst-thumbnailers
    pkgs.jq
    pkgs.kdePackages.polkit-kde-agent-1
    pkgs.mark-shot
    pkgs.mission-center
    pkgs.nautilus
    pkgs.pavucontrol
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

  xdg.configFile."systemd/user/graphical-session.target.wants/plasma-polkit-agent.service".source =
    "${pkgs.kdePackages.polkit-kde-agent-1}/share/systemd/user/plasma-polkit-agent.service";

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

  qt.enable = true;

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
        daemon = {
          autostart = true;
          enabled = true;
        };
        enter_accept = true;
        inline_height = 25;
        keymap.emacs = {
          "alt-u" = "scroll-half-page-up";
          "alt-d" = "scroll-half-page-down";
        };
        show_help = false;
        show_tabs = false;
        threads.enabled = true;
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
