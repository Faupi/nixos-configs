{ cfg, lib, pkgs, config, ... }:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.flake-configs.mango = {
    displayManager = {
      enable = mkEnableOption "DMS greeter displayManager config";
      configUser = lib.mkOption {
        type = lib.types.str;
        description = "User whose configuration should be taken for dux-greeter";
        example = "faupi";
        # TODO: Main user as default
      };
    };
  };

  config = mkIf (cfg.enable && cfg.displayManager.enable) {
    services.displayManager = {
      enable = true;
      defaultSession = "mango-uwsm";

      dux-greeter = {
        enable = true;
        # NOTE: Leave package and quickshell default - does not play well with dms flake!
        compositor.name = "mango";
        configHome = config.home-manager.users.${cfg.displayManager.configUser}.home.homeDirectory;
      };
    };

    # Inherit user's configuration
    environment.etc."mango/config.toml".source = (pkgs.formats.toml { }).generate "mango-config.toml" {
      inherit (config.home-manager.users.${cfg.displayManager.configUser}.wayland.windowManager.mango.settings)
        mouse_accel_profile
        mouse_accel_speed
        xkb_rules_layout
        xkb_rules_variant
        bindl
        ;
    };
  };
}
