{ pkgs, fop-utils, ... }:
let
  fonts = import "${fop-utils.paths.shared}/fonts.nix";
in
{
  home.packages = fonts.packages pkgs;

  fonts.fontconfig = fonts.fonts.fontconfig;

  gtk.font = {
    # NOTE: Normally is set to sans-serif, and works for GTK and everything BESIDES chromium. Updating 26.05->26.11 somehow breaks fontconfig integration in chromium. So that's why Outfit is set here again.
    name = "Outfit";
    size = 12;
  };

  qt.qt6ctSettings.Fonts = {
    # Push thin weight, as "Regular" is even lighter than Thin, making it impossible to read.
    # NOTE: Only some apps really resolve weight on their own and pick the right one, so this is pretty necessary.
    # NOTE: Double quotation is required.
    general = "\"Outfit,12,-1,5,25,0,0,0,0,0\"";
  };
}
