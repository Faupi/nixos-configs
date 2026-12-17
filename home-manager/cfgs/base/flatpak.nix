{ inputs, lib, config, ... }:
{
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];

  options.services.flatpak.baseOverride = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    description = "Base Flatpak sandbox override shared by application modules";
    internal = true;
    readOnly = true;
    default = {
      Environment = {
        # Make host profile data available when its filesystem is mounted.
        XDG_DATA_DIRS = lib.makeSearchPath "share" [
          config.home.profileDirectory
          "${config.home.homeDirectory}/.local"
          "/app"
        ];
      };

      Context = {
        devices = [
          "!all"

          "dri"
        ];

        shared = [
          "!ipc"
        ];

        sockets = [
          "!x11"
          "!fallback-x11"
          "!cups"
          "!pcsc"

          "wayland"
          "pulseaudio"
        ];

        features = [
          "!devel"
        ];

        filesystems = [
          "!host"
          "!xdg-run/speech-dispatcher"
          "!/run/.heim_org.h5l.kcm-socket"
        ];
      };

      "System Bus Policy" = {
        "org.freedesktop.Flatpak" = "none"; # flatpak-spawn - arbitrary command execution on host
        "org.freedesktop.NetworkManager" = "none"; # Not needed
        "org.freedesktop.Avahi" = "none"; # Not needed, avahi DNS resolution is not tied to this anyway
        "org.a11y.Bus" = "none"; # Not needed, accessibility support
      };
    };
  };

  config = {
    services.flatpak = {
      enable = true;

      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };

      overrides = {
        writeMode = "replace"; # Always hard-sync with nix config
        settings.global = config.services.flatpak.baseOverride;
      };
    };
  };
}
