{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.hardware.nvidia.enabled {
    nixpkgs.config.allowUnfreePackages = [ "nvidia-settings" "nvidia-x11" ];

    hardware.nvidia = {
      open = true;
      powerManagement.enable = true;
      # Back up VRAM on disk instead of tmpfs during suspend.
      moduleParams.nvidia.NVreg_TemporaryFilePath = "/var/tmp";
    };
  };
}
