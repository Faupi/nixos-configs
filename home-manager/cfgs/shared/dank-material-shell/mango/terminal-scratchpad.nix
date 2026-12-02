{ lib, pkgs, cfg, ... }:
let
  inherit (lib) getExe mkIf;
in
{
  config = mkIf cfg.enable {
    wayland.windowManager.mango.settings = {
      window_rule = [
        "app_id:^scratchpad-terminal$,is_named_scratchpad:1,width:0.9,height:0.8,stay_focused:1"
      ];
      bind = [
        "SUPER,grave,toggle_named_scratchpad,scratchpad-terminal,none,${getExe pkgs.kitty} --app-id=scratchpad-terminal"
      ];
    };
  };
}
