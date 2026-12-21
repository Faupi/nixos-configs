{ config, lib, ... }:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.flake-configs.rio;
in
{
  options.flake-configs.rio = {
    enable = mkEnableOption "Rio terminal emulator";
  };

  config = mkIf cfg.enable {
    programs.rio = {
      enable = true;

      settings = {
        confirm-before-quit = false;

        bindings.keys = [
          {
            key = "left";
            "with" = "control | shift";
            action = "SelectPrevTab";
          }
          {
            key = "right";
            "with" = "control | shift";
            action = "SelectNextTab";
          }
        ];

        cursor = {
          shape = "block";
          blinking = true;
          blinking-interval = 500;
        };

        navigation = {
          mode = "Tab";
          hide-if-single = true;
        };

        notify-on-command-finish = {
          when = "unfocused";
          bell = false;
          notify = true;
          after = 5000;
        };

        colors = {
          cursor = "#FB8C00"; # Primary in DMS 
          vi-cursor = "#FB8C00";
          background = "#040404"; # Slightly higher than black (surfaceContainer in DMS)

          selection-background = "#FB8C00";
          selection-foreground = "#000000";

          # Mostly Kitty defaults
          black = "#000000";
          red = "#cc0403";
          green = "#19cb00";
          yellow = "#cecb00";
          blue = "#0d73cc";
          magenta = "#cb1ed1";
          cyan = "#0dcdcd";
          white = "#dddddd";

          light-black = "#767676";
          light-red = "#f2201f";
          light-green = "#23fd00";
          light-yellow = "#fffd00";
          light-blue = "#1a8fff";
          light-magenta = "#fd28ff";
          light-cyan = "#14ffff";
          light-white = "#ffffff";
          light-foreground = "#dddddd";

          dim-black = "#000000";
          dim-red = "#520201";
          dim-green = "#0a5100";
          dim-yellow = "#525100";
          dim-blue = "#052e52";
          dim-magenta = "#510c54";
          dim-cyan = "#055252";
          dim-white = "#585858";
          dim-foreground = "#585858";

          tabs = "#767676";
          tabs-active = "#dddddd";
          bar = "#000000";
          split = "#767676";
          split-active = "#dddddd";

          search-match-background = "#fffacd";
          search-match-foreground = "#000000";
          search-focused-match-background = "#fffd00";
          search-focused-match-foreground = "#000000";

          hint-foreground = "#000000";
          hint-background = "#fffd00";
        };

        fonts = {
          family = "monospace";
          size = 17; # Sweet spot for size and consistent spacing in braille characters 

          # Preserve Rio's built-in box drawing and block characters.
          use-drawable-chars = true;
        };
      };
    };
  };
}
