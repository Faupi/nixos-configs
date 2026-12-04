{ pkgs, ... }: {
  boot = {
    kernelParams = [
      "video=eDP-1:panel_orientation=left_side_up" # Screen orientation
      # NOTE: Leave "amdgpu.sg_display=0" - used to fix white screen flashes https://www.phoronix.com/news/AMD-Scatter-Gather-Re-Enabled, but has been fixed and instead this option causes framebuffer ENOMEM issues if added.
      # NOTE: GPU recovery is enabled globally on flake
    ];
  };

  jovian.hardware.has.amd.gpu = true;

  hardware = {
    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };

    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        vulkan-loader
      ];
    };
  };

  services.xserver.videoDrivers = [ "amdgpu" ];

  environment.systemPackages = with pkgs; [
    amdgpu_top
  ];
}
