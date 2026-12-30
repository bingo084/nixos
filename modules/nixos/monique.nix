{
  config,
  lib,
  ...
}: let
  cfg = config.programs.monique;
in {
  programs.monique = {
    enable = lib.mkDefault true;
    enablePolkit = false;
  };

  systemd.user.services.moniqued = lib.mkIf cfg.enable {
    # The upstream unit starts moniqued by name.
    serviceConfig.ExecSearchPath = "${cfg.package}/bin";
    wantedBy = [ "graphical-session.target" ];
  };

  home-manager.users.bingo = lib.mkIf cfg.enable {
    xdg.writableConfigFile."monique/settings.json" = {
      mode = "merge";
      settings.monitor_config_name = "generated/monitors";
    };
  };
}
