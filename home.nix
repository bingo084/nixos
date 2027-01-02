{
  config,
  importModules,
  pkgs,
  ...
}: {
  imports = importModules ./modules/home;

  home.stateVersion = "26.11";

  dconf.settings."org/blueman/general".plugin-list = [
    "!StatusIcon"
    "!ShowConnected"
  ];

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
    pkgs.gh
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

  xdg.configFile = {
    "systemd/user/graphical-session.target.d/polkit.conf".text = /* ini */ ''
      [Unit]
      Wants=plasma-polkit-agent.service
      Before=plasma-polkit-agent.service
    '';

    "systemd/user/plasma-polkit-agent.service.d/input-method.conf".text = /* ini */ ''
      [Service]
      Environment=QT_IM_MODULE=compose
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
