{ config, lib, inputs, fop-utils, ... }:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.flake-configs.telegram;
in
{
  imports = [
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
  ];

  options.flake-configs.telegram = {
    enable = mkEnableOption "Telegram";
  };

  config = mkIf cfg.enable {
    services.flatpak = {
      enable = true;

      packages = [
        "org.telegram.desktop"
      ];

      overrides.settings."org.telegram.desktop" = fop-utils.recursiveMerge [
        config.services.flatpak.baseOverride

        {
          Context = {
            devices = [ "dri" ];
            shared = [ "network" ];
          };

          "Session Bus Policy" = {
            "org.kde.StatusNotifierWatcher" = "talk";
            "org.freedesktop.Notifications" = "talk";

            "org.gnome.Mutter.IdleMonitor" = "none";
            "com.canonical.AppMenu.Registrar" = "none";
            "org.ayatana.indicator.application" = "none";
            "com.canonical.indicator.application" = "none";
            "org.sigxcpu.Feedback" = "none";
          };

          "System Bus Policy" = {
            "org.freedesktop.login1" = "none";
            "org.bluez" = "none";
          };
        }
      ];
    };
  };
}
