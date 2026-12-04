{ inputs, lib, config, ... }:

let
  channels = {
    # Take the actual nixpkgs the system was built with (what called nixosSystem under the flake)
    nixpkgs = config.nixpkgs.flake.source;

    # Specific extra channels
    stable = inputs.nixpkgs;
    unstable = inputs.nixpkgs-unstable;
    bleeding = inputs.nixpkgs-bleeding;
  };

  allowUnfree = true;

  channelNixPath = lib.mapAttrsToList
    (name: input: "${name}=${toString input}")
    channels;

  channelRegistry = lib.mapAttrs
    (_: input: { flake = input; })
    (removeAttrs channels [ "nixpkgs" ]); # NixOS already manages its own nixpkgs registry

  overlayEntries = lib.concatStringsSep "\n"
    (lib.mapAttrsToList
      (name: input: ''
        ${builtins.toJSON name} = import ${toString input} {
          inherit (prev) system;
          config.allowUnfree = ${if allowUnfree then "true" else "false"};
        };
      '')
      channels);

in
{
  nix = {
    nixPath = channelNixPath ++ [
      "nixpkgs-overlays=/etc/nixpkgs/overlays"
      "nixos-system=${toString channels.nixpkgs}/nixos"
    ];

    registry = channelRegistry;
  };

  environment.etc."nixpkgs/overlays/flake-channels.nix".text = ''
    final: prev: {
      ${overlayEntries}
    }
  '';
}
