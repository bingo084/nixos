{
  config,
  lib,
  pkgs,
  ...
}: {
  services.xremap = {
    enable = lib.mkDefault true;
    package = pkgs.xremap;
    serviceMode = "user";
    userName = "bingo";
    mouse = true;
    extraArgs = [ "--desktop" "niri" "--watch=config,device" ];
    yamlConfig = builtins.readFile ./config.yml;
  };

  systemd.user.services.xremap = lib.mkIf config.services.xremap.enable {
    unitConfig.ConditionUser = config.services.xremap.userName;
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      Restart = "on-failure";
      Slice = "background-graphical.slice";
      Type = "exec";
    };
  };
}
