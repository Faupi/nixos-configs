{
  inputs = {
    #region Flake 
    flake-utils.url = "github:numtide/flake-utils";

    # Database of available programs for flake-based systems (command-not-found compat)
    flake-programs-sqlite = {
      url = "github:wamserma/flake-programs-sqlite";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-input-patcher = {
      url = "github:jfly/flake-input-patcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #endregion


    #region Core 
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz"; # Tracks nixos-{version} branch on nixpkgs github
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    nixpkgs-bleeding.url = "github:NixOS/nixpkgs/master";

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hm-mutable-files = {
      url = "github:komar007/hm-mutable-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #endregion


    #region Desktop environment 
    nixgl.url = "github:guibou/nixGL";

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:pjones/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    #endregion


    #region Applications 
    blender.url = "github:edolstra/nix-warez?dir=blender";
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    #endregion


    #region Gaming 
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    playit = {
      url = "github:pedorich-n/playit-nixos-module";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Bleeding edge packages with caches (e.g. Jovian Deck kernel)
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    # Steamdeck components
    # TODO: Apply pipewire arg patch locally, use module from chaotic
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";

    # Utility for managing WiVRn sessions with hooks
    wivrn-connection-manager = {
      url = "github:Kirottu/wivrn-connection-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #endregion
  };

  outputs = unpatchedInputs:
    let
      patcher = unpatchedInputs.flake-input-patcher.lib.x86_64-linux;

      inputs = patcher.patch {
        inherit unpatchedInputs;
        flakePath = ./.;
        patchSpec = {
          nixpkgs.patches = [
            (patcher.fetchpatch {
              name = "nixos/dux-greeter: fix mango reference in dux-greeter";
              url = "https://github.com/Faupi/nixpkgs/commit/a50b3f82727f5836b2c2a9a3dda2ffa2248cbd74.diff";
              hash = "sha256-EGwhAaWLtibG5y+kD87xFc0HjiT56zb/uQaxGd/KemI=";
            })
          ];

          jovian.patches = [
            (patcher.fetchpatch {
              name = "fix: remove pipewire arg on steam";
              url = "https://github.com/Jovian-Experiments/Jovian-NixOS/compare/development...Faupi:remove-pipewire-arg.diff";
              hash = "sha256-2wADJZiuN8ft6+V4vS4x6CqE7WIIueqOX43pOmOT/BQ=";
            })
          ];

          # mangowm.patches = [
          #   (patcher.fetchpatch {
          #     name = "revert shield revert - use new shield handling";
          #     url = "https://github.com/mangowm/mango/compare/main...Faupi:mango:revert-shield-revert.diff";
          #     hash = "sha256-NSRjKtni2TdDh1Rcd6CFiiTJ4KNcR8XGCustD7O1rkA=";
          #   })

          #   (patcher.fetchpatch {
          #     name = "fix: clip capture shield only against regular windows";
          #     url = "https://github.com/mangowm/mango/compare/main...Faupi:mango:fix/overlay-shield.diff";
          #     hash = "sha256-U+LQTePCD2SCBkruQHQ7uFE4errwEtWLi5u5cGnV5JA=";
          #   })
          # ];
        };
      };
    in
    import ./flake-outputs.nix inputs;
}
