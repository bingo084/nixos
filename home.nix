{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./modules/home/btop.nix
    ./modules/home/codex.nix
    ./modules/home/fcitx5.nix
    ./modules/home/fish.nix
    ./modules/home/git-clone.nix
    ./modules/home/git.nix
    ./modules/home/kitty
    ./modules/home/matugen
    ./modules/home/mihomo.nix
    ./modules/home/neovim
    ./modules/home/niri
    ./modules/home/quickshell
    ./modules/home/rbw.nix
    ./modules/home/rime
    ./modules/home/secrets
    ./modules/home/ssh
    ./modules/home/starship.nix
    ./modules/home/wallpaper
    ./modules/home/writable-config-file.nix
    ./modules/home/yazi.nix
  ];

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
    pkgs.mactahoe-icon-theme
    pkgs.mark-shot
    # Remove once nixpkgs includes NixOS/nixpkgs#607267 (nvtop source path).
    (pkgs.mission-center.overrideAttrs (old: {
      postPatch =
        builtins.replaceStrings
        [ "build/native/nvtop-src" ]
        [ "build/magpie-platform-linux/native/nvtop-src" ]
        old.postPatch;
    }))
    pkgs.nautilus
    pkgs.pavucontrol
    # Remove once nixpkgs includes NixOS/nixpkgs#607145 (Nettle 3 for librtmp.so).
    (pkgs.qq.overrideAttrs (old: {
      buildInputs = old.buildInputs ++ [ pkgs.nettle_3 ];
    }))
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
