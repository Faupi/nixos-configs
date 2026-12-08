{ pkgs, fop-utils, ... }:
let
  fonts = import "${fop-utils.paths.shared}/fonts.nix";
in
{
  fonts.packages = fonts.packages pkgs;

  fonts.fontconfig = fonts.fonts.fontconfig;
}
