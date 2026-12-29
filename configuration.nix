{
  config,
  lib,
  nix-packages,
  pkgs,
  ...
}: {
  imports = [ ./hardware-configuration.nix ];

  # Boot
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };

  boot.loader.efi.canTouchEfiVariables = true;

  # Filesystems
  fileSystems = let
    btrfsOptions = [ "compress=zstd:3" "noatime" ];
  in {
    "/".options = btrfsOptions;
    "/home".options = btrfsOptions;
    "/nix".options = btrfsOptions;
  };

  services.btrfs.autoScrub.enable = true;
  zramSwap.enable = true;

  # Networking
  networking.hostName = "nixos-vm";
  networking.networkmanager.enable = true;

  services.mihomo = {
    enable = lib.mkDefault true;
    configFile = "/home/bingo/.config/mihomo/mihomo.yaml";
    processesInfo = true;
    tunMode = true;
  };

  # Only the initial clone signals a start. Editing YAML never starts the service.
  systemd = lib.mkIf config.services.mihomo.enable {
    services.mihomo.unitConfig.ConditionPathExists = config.services.mihomo.configFile;
    paths.mihomo = {
      wantedBy = [ "multi-user.target" ];
      pathConfig.PathChanged = "/home/bingo/.config/mihomo/.git/clone-complete";
    };
  };

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Localization
  time.timeZone = "Asia/Shanghai";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocales = [ "zh_CN.UTF-8/UTF-8" ];
  };

  # User
  users.users.bingo = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.fish;

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ4SDLnUG3kKQmIPzS7s2ufK0+m5w6t1pGftQljrOmvO"
    ];
  };

  # SSH
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # Desktop
  fonts = {
    packages = [
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.sarasa-gothic
    ];

    fontconfig.defaultFonts = {
      monospace = [ "JetBrainsMonoNL Nerd Font" "Sarasa Mono SC" "Noto Sans Mono CJK SC" ];
      sansSerif = [ "Sarasa UI SC" "Noto Sans CJK SC" ];
      serif = [ "Noto Serif CJK SC" ];
    };
  };

  gtk.iconCache.enable = true;
  programs.niri.enable = true;
  programs.seahorse.enable = true;
  security.rtkit.enable = true;

  services.gnome.gcr-ssh-agent.enable = false;

  services.greetd = {
    enable = true;
    settings = {
      default_session.command = "${pkgs.greetd}/bin/agreety --cmd niri-session";
      initial_session = {
        command = "niri-session";
        user = "bingo";
      };
    };
  };

  services.gvfs.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # Programs
  programs.fish.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  environment.systemPackages = with pkgs; [
    git
    hitahoe-icon-theme
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.bingo = import ./home.nix;
  };

  # Nix
  nixpkgs.config.allowUnfreePackages = [
    "apple_cursor"
    "google-chrome"
    "qq"
  ];
  nixpkgs.overlays = [
    (final: _prev: import nix-packages { pkgs = final; })
    (final: _prev: {
      hitahoe-icon-theme = final.callPackage ./packages/hitahoe-icon-theme.nix {};
      mactahoe-icon-theme = final.callPackage ./packages/mactahoe-icon-theme.nix {};
      mark-shot = final.callPackage ./packages/mark-shot.nix {};
      rbw-pinentry = final.callPackage ./packages/rbw-pinentry.nix {};
    })
  ];

  nix.channel.enable = false;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.settings = {
    auto-optimise-store = true;
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"
      "https://mirror.sjtu.edu.cn/nix-channels/store?priority=20"
    ];
  };

  system.stateVersion = "26.11";
}
