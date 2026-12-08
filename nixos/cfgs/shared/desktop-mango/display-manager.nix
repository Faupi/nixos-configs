{ cfg, lib, pkgs, config, ... }:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.flake-configs.mango = {
    displayManager = {
      enable = mkEnableOption "DMS greeter displayManager config";
      userConfigHome = lib.mkOption {
        type = lib.types.path;
        default = "/home/faupi"; # TODO: Main user
      };
    };
  };

  config = mkIf (cfg.enable && cfg.displayManager.enable) {
    services.displayManager = {
      enable = true;
      defaultSession = "mango-uwsm";

      dux-greeter = {
        enable = true;
        # Leave package and quickshell default - does not play well with dms flake!
        compositor.name = "mango";
        configHome = cfg.displayManager.userConfigHome;
      };
    };

    # Inherit user's configuration
    environment.etc."mango/config.toml".source = (pkgs.formats.toml { }).generate "mango-config.toml" {
      inherit (config.home-manager.users.faupi.wayland.windowManager.mango.settings) # TODO: Main user
        mouse_accel_profile
        mouse_accel_speed
        xkb_rules_layout
        xkb_rules_variant
        bindl
        ;
    };
  };
}
