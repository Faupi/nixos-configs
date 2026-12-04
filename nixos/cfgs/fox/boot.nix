{ pkgs, lib, ... }: {
  boot = {
    # TODO: Maybe remove if https://github.com/CachyOS/linux-cachyos/issues/1194 passes through?
    kernelPackages = pkgs.linuxKernel.packagesFor (pkgs.cachyosKernels.linux-cachyos-deckify.override {
      structuredExtraConfig = {
        AMD_PRIVATE_COLOR = lib.kernel.yes;
      };
    });
    # extraModulePackages = with config.boot.kernelPackages; [];

    initrd.availableKernelModules = [
      "amdgpu"
      "nvme"
      "xhci_pci"
      "thunderbolt"
      "usbhid"
      "usb_storage"
      "sd_mod"
      "sdhci_pci"
      "rtsx_pci_sdmmc"
    ];
    blacklistedKernelModules = [
      "zenpower" # Avoid potential conflicts with k10temp
    ];
    kernelModules = [
      "msr"
      "k10temp" # Proper temperature monitoring (for e.g. MangoHud)
    ];

    loader = {
      # TODO: Find a reasonable way to use the bootloader menu without the need for peripherals
      systemd-boot = {
        enable = true;
        editor = true;
        consoleMode = "1";
      };
      timeout = 0; # Mostly to skip on hibernation - hold ESC while booting instead
    };

    ntsync.enable = true;

    # Enable SysRq (REISUB)
    kernel.sysctl."kernel.sysrq" = 1;
  };
}
