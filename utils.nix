# TODO: Create system and home-manager scoped variants/wrappers to eliminate the need to switch and repeat arguments

{ lib, ... }:
with lib;
rec {
  # Pointers to important locations
  paths = {
    nixosModules = ./nixos/modules;
    nixosConfigs = ./nixos/cfgs;
    nixosSharedConfigs = ./nixos/cfgs/shared;

    homeModules = ./home-manager/modules;
    homeConfigs = ./home-manager/cfgs;
    homeSharedConfigs = ./home-manager/cfgs/shared;

    shared = ./shared;
    assets = ./assets;
  };

  # Recursively merges lists of attrsets
  # https://stackoverflow.com/a/54505212
  recursiveMerge = (with lib;
    attrList:
    let
      f = attrPath:
        zipAttrsWith (n: values:
          if tail values == [ ] then
            head values
          else if all isList values then
            unique (concatLists values)
          else if all isAttrs values then
            f (attrPath ++ [ n ]) values
          else
            last values);
    in
    f [ ] attrList);

  # Simple wrapper for mkIf to handle an else statement
  # https://discourse.nixos.org/t/mkif-vs-if-then/28521/4
  mkIfElse = p: yes: no: lib.mkMerge [
    (lib.mkIf p yes)
    (lib.mkIf (!p) no)
  ];

  # Wraps package binary with env variables and arguments
  wrapPkgBinary =
    { pkgs
    , package
    , binary ? null
    , nameAffix
    , variables ? { }
    , arguments ? [ ]
    }@args:
    let
      binaryName =
        if binary != null then
          binary
        else if package.meta ? mainProgram then
          package.meta.mainProgram
        else
          package.pname;

      wrapperArgs =
        lib.flatten
          (
            lib.mapAttrsToList
              (name: value:
                if value == null then
                  [ "--unset" name ]
                else if builtins.isAttrs value then
                  [
                    "--${value.mode}"
                    name
                    (value.separator or ":")
                    (toString value.value)
                  ]
                else
                  [
                    "--set"
                    name
                    (toString value)
                  ]
              )
              variables
          )
        ++ lib.concatMap (arg: [ "--add-flags" arg ]) arguments;

      wrappedDerivation = pkgs.symlinkJoin {
        name = "${package.name}-${nameAffix}";
        inherit (package) pname version meta;

        paths = [ package ];

        nativeBuildInputs = [ pkgs.makeWrapper ];

        postBuild = ''
          rm "$out/bin/${binaryName}"

          makeWrapper "${package}/bin/${binaryName}" "$out/bin/${binaryName}" \
            ${lib.escapeShellArgs wrapperArgs}
        '';
      };
    in
    (wrappedDerivation.overrideAttrs (old: {
      passthru = (old.passthru or { }) // {
        override = pkgArgs: (wrapPkgBinary (
          args // {
            package = package.override pkgArgs;
          }
        ));
      };
    }));

  # Forces the NIXOS_OZONE_WL to unset so the target binary doesn't try to run under Wayland
  disableWayland = { package, binary ? null, pkgs }:
    (
      wrapPkgBinary {
        inherit package binary pkgs;
        nameAffix = "x11";
        variables = {
          NIXOS_OZONE_WL = null; # Unset
        };
      }
    );

  # Forces the NIXOS_OZONE_WL on so the target binary tries to run under Wayland
  enableWayland = { package, binary ? null, pkgs }:
    (
      wrapPkgBinary {
        inherit package binary pkgs;
        nameAffix = "wayland";
        variables = {
          NIXOS_OZONE_WL = 1;
          XDG_SESSION_TYPE = "wayland";
        };
      }
    );

  # Runs a command under a derivation and returns its output
  # NOTE: This is sandboxed, so at most it's useable to get simple properties from derivations
  # TODO: Fucked, doesn't work on remote builders for some reason
  runCommand = pkgs: inputs: command:
    let
      script = pkgs.writeShellScript "runcommand-script" command;

      wrappingDerivation = pkgs.stdenv.mkDerivation {
        name = "runcommand";
        buildInputs = inputs;

        dontUnpack = true;
        dontConfigure = true;
        dontInstall = true;

        buildPhase = ''
          mkdir -p $out
          ${script} > $out/result
        '';
      };
      output = builtins.readFile "${wrappingDerivation}/result";
    in
    output;

  # Retrieves the font family of a supplied font package
  getFontFamily = pkgs: fontPackage: fontFileSubstring: (
    runCommand pkgs [ fontPackage pkgs.fontconfig ] ''
      find '${fontPackage}' -type f \( -iname "*${fontFileSubstring}*.ttf" -o -iname "*${fontFileSubstring}*.otf" \) -exec fc-query {} \; -quit \
      | grep '^\s\+family:' \
      | cut -d'"' -f2
    ''
  );

  # Remaps a list of attrsets to a nested attrset, keyed by the passed field
  # https://discourse.nixos.org/t/list-to-attribute-set/20929/4
  listToAttrsKeyed = field: list:
    builtins.listToAttrs (map
      (v: {
        name = v.${field};
        value = v;
      })
      list);

  # Applies mkOverride recursively to a whole attrset
  mkOverrideRecursively = level: attrset: (
    lib.mapAttrsRecursive
      (path: value:
        if lib.isAttrs value
        then mkOverrideRecursively level value
        else lib.mkOverride level value
      )
      attrset
  );
  # Helpers for build-in overrides
  # https://github.com/NixOS/nixpkgs/blob/045bc15dcb4e7d266a315e6cac126a57516b5555/lib/modules.nix#L1019-L1024
  mkDefaultRecursively = attrset: (mkOverrideRecursively 1000 attrset);
  mkForceRecursively = attrset: (mkOverrideRecursively 50 attrset);

  toRecursiveINI = attrs:
    with generators;
    let
      mkSectionName = name: name;

      flattenAttrs =
        let
          recurse = path: value:
            if isAttrs value && !isDerivation value then
              mapAttrsToList (name: value: recurse ([ name ] ++ path) value) value
            else if length path > 1 then {
              ${concatStringsSep "][" (reverseList (tail path))}.${head path} = value;
            } else {
              ${head path} = value;
            };
        in
        attrs: foldl recursiveUpdate { } (flatten (recurse [ ] attrs));

      toINI_ = generators.toINI { inherit mkSectionName; };
    in
    toINI_ (flattenAttrs attrs);

  # TODO: Detect system 32/64bit architecture, skip optimizations here if need be
  # https://github.com/Nix-QChem/NixOS-QChem/blob/461b04cc9b6fc2173fc37c6c29f1253ed443f92e/lib.nix
  # Create a stdenv with CPU optimizations
  mkOptimizedStdenv = pkgs: stdenv: arch: extraCFlags:
    (pkgs.withCFlags ("-march=${arch} -mtune=${arch} " + toString extraCFlags) stdenv).override {
      name = stdenv.name + "-${arch}";

      # Make sure respective CPU features are set
      hostPlatform = stdenv.hostPlatform //
        lib.mapAttrs (p: a: a arch) lib.systems.architectures.predicates;
    };

  # Optimizes a package for given architecture 
  mkOptimizedPackage = pkgs: package: arch: extraCFlags:
    (package.override { stdenv = mkOptimizedStdenv pkgs package.stdenv arch extraCFlags; }).overrideAttrs (old: {
      pname = old.pname + "-${arch}";
    });

  # Uses upstream nixpkgs utility to target local native CPU (locked to local build)
  # https://github.com/NixOS/nixpkgs/blob/c8baaf52bb105c42276f6286a7e8c317c890cbc4/pkgs/stdenv/adapters.nix#L283-L297
  mkLocalOptimizedPackage = pkgs: package: extraCFlags:
    (package.override (old: {
      stdenv = (pkgs.withCFlags extraCFlags (pkgs.impureUseNativeOptimizations package.stdenv)).override {
        name = old.stdenv.name + "-native";
      };
    })).overrideAttrs (old: {
      pname = old.pname + "-native";
    });

  # Reads a file and creates a new one with string replacements with the same syntax as `builtins.replaceStrings`
  replaceInFile = from: to: file: (
    builtins.toFile "replaceInFile" (
      builtins.replaceStrings from to (
        builtins.readFile file)
    )
  );

  # Creates an attrset for use in mimeApps to set default applications
  mimeDefaultsFor = desktopFile: mimeList:
    lib.genAttrs mimeList (_: [ desktopFile ]);

  # Adds mimetypes to a desktop file - #WARN: Modifies build!
  addMimeToDesktop = { pkgs, package, desktopFilePath, mimeTypes }:
    let
      ci = getExe pkgs.crudini;
    in
    package.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + /*sh*/''
        f="$out/${desktopFilePath}"
        ${ci} --set "$f" "Desktop Entry" MimeType \
          "$(${ci} --get "$f" "Desktop Entry" MimeType 2>/dev/null)${concatStringsSep ";" mimeTypes};"
      '';
    });

  # Creates a desktop file with custom overlaid options (could be made more general)
  mkPatchedDesktopFile =
    { pkgs
    , package
    , desktopName
    , desktopPath ? "share/applications/${desktopName}"
    , mimeTypes ? [ ]
    }:
    let
      upstream = "${package}/${desktopPath}";
      mkMimeSuffix = _mimeTypes:
        if _mimeTypes == [ ] then ""
        else lib.concatStringsSep ";" _mimeTypes + ";";
      mimeSuffix = mkMimeSuffix mimeTypes;
    in
    pkgs.runCommand desktopName { nativeBuildInputs = [ pkgs.crudini ]; } /*sh*/''
      set -euo pipefail
      install -Dm755 ${upstream} $out

      crudini --set "$out" "Desktop Entry" MimeType \
        "$(crudini --get "$out" "Desktop Entry" MimeType 2>/dev/null || true)${mimeSuffix}"
    '';

  # Rasterizes an SVG file. Uses Skia for the support of adaptive dithering of gradients and other fancy things.
  # Admitedly having to do `rasterizeSVG pkgs {...}` is quite silly
  rasterizeSVG = pkgs:
    let
      defaultHtml = pkgs.writeText "container.html" /*html*/''
        <!DOCTYPE html>
        <html>
          <body style="margin: 0; overflow: hidden; background: #000">
            <img
              src="input.svg"
              style="display: block; width: 100%; height: 100%; object-fit: cover"
            />
          </body>
        </html>
      '';

      chromium23Pkgs = import
        (fetchTarball {
          url = "https://github.com/NixOS/nixpkgs/archive/205fd4226592cc83fd4c0885a3e4c9c400efabb5.tar.gz";
          sha256 = "sha256-zwVvxrdIzralnSbcpghA92tWu2DV2lwv89xZc8MTrbg=";
        })
        { inherit (pkgs.stdenv.hostPlatform) system; };

      chromium23 = chromium23Pkgs.chromium;
    in
    { svg
    , width
    , height
    , htmlTemplate ? defaultHtml
    , chromium ? chromium23
    }:
    let
      svgName =
        builtins.replaceStrings
          [ ".svg" ]
          [ "" ]
          (baseNameOf (toString svg));
    in
    pkgs.runCommand "${svgName}-${toString width}x${toString height}.png" { nativeBuildInputs = [ chromium ]; }
      ''
        cp '${svg}' input.svg
        cp '${htmlTemplate}' container.html

        chromium \
          --headless \
          --disable-gpu \
          --no-sandbox \
          --screenshot='output.png' \
          --window-size='${toString width},${toString height}' \
          "file://$PWD/container.html"

        cp 'output.png' "$out"
      '';
}
