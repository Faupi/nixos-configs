{ inputs
, defaultNixpkgsConfig
, fop-utils
, ...
}:
let
  importChannel = flake: system: (import flake
    (defaultNixpkgsConfig system {
      includeDefaultOverlay = true;
      includeSharedOverlay = false;
    }));
in
{
  # Flake packages
  default = final: prev: (
    import ./pkgs {
      inherit (prev) lib;
      pkgs = prev;
    }
  );

  blender = inputs.blender.overlays.default;
  cachyos-kernel = inputs.nix-cachyos-kernel.overlays.pinned;
  # Shared between all systems
  shared = final: prev:
    let
      system = prev.stdenv.hostPlatform.system;

      stable = importChannel inputs.nixpkgs system;
      unstable = importChannel inputs.nixpkgs-unstable system;
      bleeding = importChannel inputs.nixpkgs-bleeding system;

      # Usage: pkgs.nur.repos.author.package
      nur = import inputs.nur {
        nurpkgs = prev;
        pkgs = prev;
      };
    in
    fop-utils.recursiveMerge [
      # Expose inputs
      {
        inherit stable unstable bleeding nur;
        spicetify-extras = inputs.spicetify-nix.legacyPackages.${system};
        programs-sqlite = inputs.flake-programs-sqlite.packages.${system}.programs-sqlite;
        zen-browser = inputs.zen-browser.packages.${system}.default;
        wivrn-connection-manager = inputs.wivrn-connection-manager.packages.${system}.default;
      }

      {
        # wlr-utils currently TRIES to get fontconfig fonts, but fails. Could be worked around with a local config with font-path, but it's better to directly load the library in a wrapper.
        wlr-utils = prev.wlr-utils.overrideAttrs (old: {
          nativeBuildInputs = (old.nativeBuildInputs or [ ])
            ++ [ final.makeWrapper ];

          postFixup = (old.postFixup or "") + ''
            for bin in $out/bin/*; do
              if [ -f "$bin" ] && [ -x "$bin" ]; then
                wrapProgram "$bin" \
                  --prefix LD_LIBRARY_PATH : ${
                    final.lib.makeLibraryPath [ final.fontconfig ]
                  }
              fi
            done
          '';
        });

        xdg-desktop-portal = prev.xdg-desktop-portal.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            # Fix FUSE mounts losing current working directory (for e.g. vscode) https://github.com/flatpak/xdg-desktop-portal/pull/2202
            (prev.fetchpatch {
              url = "https://github.com/flatpak/xdg-desktop-portal/commit/13efaf0.patch";
              excludes = [ "tests/test_document_fuse_semantics.py" ]; # Extra test that the current version does not have
              hash = "sha256-X4QAbuWtNnvAh5hTrqk+s1d3cU/e82ZDdT3nk2sEcOk=";
            })
          ];
        });
      }
    ];
}
