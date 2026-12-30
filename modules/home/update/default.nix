{
  config,
  osConfig,
  pkgs,
  ...
}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "update";
      runtimeInputs = with pkgs; [ coreutils diffutils dix git libnotify nh osConfig.nix.package python3 util-linux ];
      runtimeEnv = {
        flakeDir = "${config.home.homeDirectory}/Projects/nixos";
        NH_SUDO_ASKPASS = config.home.sessionVariables.SUDO_ASKPASS;
        preview = "${./preview.py}";
      };
      text = builtins.readFile ./update.sh;
    })
  ];
}
