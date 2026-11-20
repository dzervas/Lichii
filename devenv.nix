# SPDX-FileCopyrightText: Copyright 2026 Eden Emulator Project
# SPDX-License-Identifier: GPL-3.0-or-later

{ pkgs, lib, config, ... }:

{
  # The compiler comes from the packages (clang), not the default stdenv's gcc.
  stdenv = pkgs.stdenvNoCC;

  packages = with pkgs; [
    # essential programs
    git cmake clang gnumake ninja patch jq pkg-config
    # libraries
    openssl boost fmt_11 nlohmann_json lz4 zlib minizip zstd
    enet libopus vulkan-headers vulkan-utility-libraries
    spirv-tools spirv-headers vulkan-loader mesa unzip
    glslang python3 httplib cpp-jwt ffmpeg-headless
    libusb1 cubeb
    # eden
    qt6.qtbase qt6.qtmultimedia qt6.qtwayland qt6.qttools qt6.qtcharts
    qt6.qtwebengine qt6.qt5compat
    # eden-cli
    sdl3
    # optional components
    discord-rpc gamemode
  ];

  # Every package's dev output, for CMake to find their config files.
  env.CMAKE_PREFIX_PATH = lib.concatMapStringsSep ":" toString (lib.chooseDevOutputs config.packages);

  enterShell = ''
    # Host /usr Vulkan drivers can't load inside the Nix shell (their libdrm/libz deps
    # aren't visible to the Nix dynamic linker), so default the loader to every Mesa ICD.
    if [ -z "''${VK_DRIVER_FILES:-}" ]; then
      export VK_DRIVER_FILES="$(echo ${pkgs.mesa}/share/vulkan/icd.d/*.json | tr ' ' ':')"
    fi
  '';
}
