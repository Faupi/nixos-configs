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
    nur.url = "github:nix-community/NUR";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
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
      url = "github:mangowm/mango/311bbcdb9a91e3f9086046ea8915570cafdb2150"; # Locked for new shield version that was later reverted - see patches below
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
    playit.url = "github:pedorich-n/playit-nixos-module";

    # Bleeding edge packages with caches (e.g. Jovian Deck kernel)
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    # Steamdeck components
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";

    # Steam plugin+theme loader
    millennium = {
      # TODO: Switch to official flake once https://github.com/SteamClientHomebrew/Millennium/issues/934 is resolved. Cannot patch due to flake path diff.
      url = "github:Faupi/Millennium";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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
          jovian.patches = [
            (patcher.fetchpatch {
              name = "fix: remove pipewire arg on steam";
              url = "https://github.com/Jovian-Experiments/Jovian-NixOS/compare/development...Faupi:remove-pipewire-arg.diff";
              hash = "sha256-2wADJZiuN8ft6+V4vS4x6CqE7WIIueqOX43pOmOT/BQ=";
            })
          ];

          mangowm.patches = [
            (patcher.fetchpatch {
              name = "fix: clip capture shield only against regular windows";
              url = "https://github.com/mangowm/mango/compare/main...Faupi:mango:fix/overlay-shield.diff";
              hash = "sha256-U+LQTePCD2SCBkruQHQ7uFE4errwEtWLi5u5cGnV5JA=";
            })
          ];
        };
      };
    in
    import ./flake-outputs.nix inputs;
}
