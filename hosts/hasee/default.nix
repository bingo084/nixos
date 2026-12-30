{ pkgs, ... }: {
  networking.hostName = "hasee";
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    cpu.intel.updateMicrocode = true;
    graphics.extraPackages = [ pkgs.intel-media-driver ];
  };

  # HDMI and both DP ports are wired to the GTX 1660 Ti.
  home-manager.users.bingo.wayland.windowManager.niri.settings.debug.render-drm-device = "/dev/dri/by-path/pci-0000:01:00.0-render";
}
