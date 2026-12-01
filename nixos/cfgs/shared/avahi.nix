{ config, lib, ... }:
let
  cfg = config.flake-configs.avahi;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.flake-configs.avahi = {
    enable = mkEnableOption "Enable config set for avahi";
  };

  config = mkIf cfg.enable {
    services.avahi = {
      enable = true;
      openFirewall = true;
      nssmdns4 = true;
      nssmdns6 = true;

      settings = {
        publish = {
          disable-publishing = false;
          publish-domain = true;
          publish-workstation = true;
          publish-addresses = true;
        };
      };
    };

    # Avoid conflict with systemd-resolved
    # https://wiki.archlinux.org/title/Systemd-resolved#mDNS
    services.resolved.settings.Resolve.MulticastDNS = "resolve";
  };
}
