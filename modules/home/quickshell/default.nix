{
  config,
  lib,
  pkgs,
  ...
}: {
  home.packages = [
    pkgs.qml-niri
    pkgs.qt6.qtdeclarative
    pkgs.qt6.qtimageformats
  ];

  xdg.dataFile."icons/UserOriginal".source = config.lib.file.mkOutOfStoreSymlink "${config.home.profileDirectory}/share/icons/hicolor";

  home.gitClone.".config/quickshell" = "https://github.com/bingo084/quickshell-config.git";
  home.secretFiles.".local/share/quickshell/weather.json" = ./weather.json.tmpl;

  programs.quickshell = {
    enable = true;
    systemd.enable = true;
  };

  systemd.user.services.quickshell = let
    tools = lib.makeBinPath (with pkgs; [
      cava
      iw
      networkmanagerapplet
      pulseaudio
      qrencode
      (python3.withPackages (ps: [ ps.pygobject3 ]))
      websocat
      wtype
    ]);
  in {
    Unit.PartOf = [ "graphical-session.target" ];
    Service.Environment = [
      "GI_TYPELIB_PATH=${pkgs.gdk-pixbuf}/lib/girepository-1.0"
      "PATH=/run/wrappers/bin:${config.home.profileDirectory}/bin:/run/current-system/sw/bin:${tools}"
    ];
  };
}
