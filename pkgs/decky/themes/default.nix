{ pkgs, ... }: {
  handheld-controller-glyphs = pkgs.callPackage ./handheld-controller-glyphs.nix { };
  qam-right-side = pkgs.callPackage ./qam-right-side.nix { };
}
