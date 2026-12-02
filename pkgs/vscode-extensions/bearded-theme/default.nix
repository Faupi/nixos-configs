{ fetchFromGitHub
, vscode-utils
, nodejs
, fetchNpmDeps
, npmHooks
, pkg-config
, python3
, libsecret
}:
vscode-utils.buildVscodeExtension rec {
  vscodeExtPublisher = "BeardedBear";
  vscodeExtName = "bearded-theme";
  vscodeExtUniqueId = "${vscodeExtPublisher}.${vscodeExtName}";

  pname = "${vscodeExtPublisher}.${vscodeExtName}";
  version = "unstable-20260905";

  src = fetchFromGitHub {
    owner = "BeardedBear";
    repo = "bearded-theme";
    rev = "d7fe40e1977589849ab81cba0d4301c9f4396493";
    hash = "sha256-XIS0UAyoJiTKkO4MFU19GBXFoDq45KMwERErKfxspzw=";
  };

  npmDeps = fetchNpmDeps {
    inherit src;
    hash = "sha256-P3vzxEvlgMmf9E9QWOjprAkbgVaElPux5auOL21cZxo=";
  };

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    python3
  ];

  buildInputs = [
    libsecret
  ];

  buildPhase = ''
    runHook preBuild

    npm run build

    runHook postBuild
  '';

  sourceRoot = "source";
}
