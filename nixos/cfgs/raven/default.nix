{ pkgs, homeUsers, system, lib, ... }:
let
  inherit (lib) mkForce;
in
{
  imports = [
    ./hardware.nix
    # ./management.nix # Who knows when this will be needed
    ./uplink.nix
    ./virtualization.nix
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
  };

  # Mobile device, do not try to build locally if it can get everything from build caches
  system.autoUpgrade.flags = [ "--max-jobs=0" ];

  services.resolved.enable = true; # Use systemd-resolved for DNS - needed for OpenVPN despite the setting (roll eyes)
  networking = {
    networkmanager.enable = true;
    firewall = {
      interfaces.enp3s0 = {
        allowedUDPPorts = [ 53 67 ]; # For subnet DHCP
      };
    };
  };

  users.users.masp = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "nm-openvpn" "adbusers" ];
  };
  home-manager.users = {
    masp = {
      imports = [ (homeUsers.masp { inherit system; }) ];

      programs.dank-material-shell = {
        plugins.amdGpuMonitorRevive.enable = mkForce false;
      };
    };
  };

  programs = {
    kdeconnect.enable = true;

    appimage = {
      enable = true;
      binfmt = true;
    };

    openvpn3 = {
      enable = true;
      netcfg.settings.systemd_resolved = true;
      indicator = {
        enable = true;
        autoStart = true;
      };
    };

    localsend = {
      enable = true;
      openFirewall = true;
    };
  };

  services = {
    flatpak.enable = true;
    power-profiles-daemon.enable = true;
  };

  environment.systemPackages = with pkgs; [
    docker-compose
  ];
  virtualisation.docker = {
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  environment.unixODBCDrivers = with pkgs.unixodbcDrivers; [ msodbcsql18 ];

  system.stateVersion = "23.11";
}
