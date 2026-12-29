{
  config,
  osConfig,
  pkgs,
  ...
}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "update";
      runtimeInputs = with pkgs; [ coreutils diffutils git libnotify nh osConfig.nix.package util-linux ];
      runtimeEnv = {
        flakeDir = "${config.home.homeDirectory}/Projects/nixos";
        NH_SUDO_ASKPASS = config.home.sessionVariables.SUDO_ASKPASS;
      };
      text = builtins.readFile ./update.sh;
    })
  ];
}
