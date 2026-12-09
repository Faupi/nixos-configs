{ stdenv
, fetchFromGitHub
}:
stdenv.mkDerivation {
  pname = "qam-right-side";
  version = "unstable-2026-10-04";

  src = fetchFromGitHub {
    owner = "qwrwed";
    repo = "decky-css-loader-qam-right-side-fixed";
    rev = "49377ba71e47edf941a7ee8d1929c84039617190";
    hash = "sha256-yXmBVYEQZO2brfDC69EeVMmSbcfnQOEm15a2YADFIbk=";
  };

  installPhase = ''
    mkdir -p $out
    cp -a ./* $out/
  '';
}
