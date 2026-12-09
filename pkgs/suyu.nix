{ lib
, stdenv
, fetchFromGitHub
, fetchzip
, git
, cmake
, ninja
, pkg-config
, nasm
, glslang
, python3
, qt6
, qt6Packages
, boost
, openssl
, fmt
, nlohmann_json
, lz4
, zlib
, zstd
, enet
, libopus
, vulkan-headers
, vulkan-utility-libraries
, vulkan-loader
, vulkan-memory-allocator
, spirv-tools
, spirv-headers
, ffmpeg
, libusb1
, sdl3
, libGL
, libX11
, libXrandr
, libXi
, libXext
, libXcursor
, libXfixes
, libXrender
, libxcb
, libxkbcommon
, wayland
, alsa-lib
, libpulseaudio
, pipewire
, xbyak
, unordered_dense
, httplib
, simpleini
, cubeb
, sirit
, gamemode
, ...
}:

let
  frozenSrc = fetchFromGitHub {
    owner = "serge-sans-paille";
    repo = "frozen";
    rev = "61dce5ae18";
    hash = "sha256-zIczBSRDWjX9hcmYWYkbWY3NAAQwQtKhMTeHlYp4BKk=";
  };

  nx_tzdb = fetchzip {
    url = "https://git.eden-emu.dev/eden-emu/tzdb_to_nx/releases/download/230326/230326.tar.gz";
    hash = "sha256-d9pC/IcarSjvab+c2kMadCBc+1KkAoe2WG1K9+YtSvo=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "suyu";
  version = "0.0.4";

  src = fetchFromGitHub {
    owner = "suyu-emu";
    repo = "suyu-main";
    rev = "90b0fbe3d0d8148e5371345f6fbcec77892d5aa2";
    hash = "sha256-+3HVwlk//ESWJ5rFmhnfOn+68VIFma2twu5T01L95yY=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    nasm
    glslang
    python3
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtcharts
    qt6.qtmultimedia
    qt6.qtwayland
    qt6.qttools
    qt6.qt5compat
    qt6.qtwebengine
    qt6Packages.quazip

    boost
    openssl
    fmt
    nlohmann_json
    lz4
    zlib
    zstd
    enet
    libopus

    vulkan-headers
    vulkan-utility-libraries
    vulkan-loader
    vulkan-memory-allocator
    spirv-tools
    spirv-headers

    ffmpeg
    libusb1
    sdl3

    libGL
    libX11
    libXrandr
    libXi
    libXext
    libXcursor
    libXfixes
    libXrender
    libxcb
    libxkbcommon
    wayland
    alsa-lib
    libpulseaudio
    pipewire

    xbyak
    unordered_dense
    httplib
    simpleini
    cubeb
    sirit
    gamemode
    git
  ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"

    "-DENABLE_QT=ON"
    "-DYUZU_USE_BUNDLED_QT=OFF"
    "-DYUZU_USE_QT_MULTIMEDIA=OFF"
    "-DYUZU_USE_QT_WEB_ENGINE=OFF"

    "-DYUZU_CMD=ON"
    "-DYUZU_TESTS=OFF"
    "-DBUILD_TESTING=OFF"

    "-DENABLE_WEB_SERVICE=OFF"
    "-DENABLE_UPDATE_CHECKER=OFF"
    "-DUSE_DISCORD_PRESENCE=OFF"

    "-DCPMUTIL_OFFLINE=ON"
    "-DENABLE_CUBEB=ON"
    "-DENABLE_SDL3=ON"
    "-DYUZU_USE_BUNDLED_SDL3=OFF"

    "-DYUZU_USE_BUNDLED_SIRIT=OFF"
    "-Dsirit_FORCE_SYSTEM=ON"
    "-DVulkanMemoryAllocator_FORCE_SYSTEM=ON"
    "-Dgamemode_FORCE_SYSTEM=ON"
    "-DQuaZip-Qt6_FORCE_SYSTEM=ON"
    "-Dcubeb_FORCE_SYSTEM=ON"
    "-Dunordered_dense_FORCE_SYSTEM=ON"

    "-Dfrozen_CUSTOM_DIR=${frozenSrc}"
    "-Dnx_tzdb_CUSTOM_DIR=${nx_tzdb}"

    "-DYUZU_USE_BUNDLED_FFMPEG=OFF"
    "-DYUZU_USE_EXTERNAL_FFMPEG=OFF"

    "-DYUZU_INSTALL_UDEV_RULES=ON"
  ];

  postPatch = ''
    substituteInPlace src/common/net/net.cpp \
      --replace-fail \
        '!response.headers.contains("content-type")' \
        'response.headers.find("content-type") == response.headers.end()'

    substituteInPlace src/core/arm/recomp/timing_watch.cpp \
      --replace-fail 'ns / 1e6' 'static_cast<double>(ns) / 1e6' \
      --replace-fail 'w.calls / up' 'static_cast<double>(w.calls) / up' \
      --replace-fail 'callers[i].first / up' 'static_cast<double>(callers[i].first) / up' \
      --replace-fail 'args[i].first / up' 'static_cast<double>(args[i].first) / up'
  '';

  postInstall = ''
    install -Dm644 ${finalAttrs.src}/dist/suyu.svg \
      $out/share/icons/hicolor/scalable/apps/suyu.svg
  '';

  meta = {
    description = "Nintendo Switch emulator";
    homepage = "https://github.com/suyu-emu/suyu-main";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "suyu";
  };
})
