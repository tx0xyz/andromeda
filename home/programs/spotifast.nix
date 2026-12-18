# Spotifast wrapped in an FHS environment so Spotify's precompiled Soloist
# playback binary can resolve its dynamic linker and shared libraries
# (glibc, libatomic, libpulse, pipewire, dbus) cleanly on NixOS.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  spotifastFhs = pkgs.buildFHSEnv {
    name = "spotifast";
    targetPkgs =
      p: with p; [
        spotifast
        stdenv.cc.cc.lib # libstdc++, libgcc_s, libatomic (required by Soloist)
        alsa-lib
        libpulseaudio # dlopen'd by Soloist for playback
        pipewire
        dbus
        openssl
        zlib
        curl
        cacert
        fontconfig
        freetype
        wayland
        libxkbcommon
        libGL
        libx11
        libxcursor
        libxi
        libxrandr
        libxcb
        vulkan-loader
      ];
    runScript = "${pkgs.spotifast}/bin/spotifast";
    extraInstallCommands = ''
      mkdir -p "$out/share"
      ln -s ${pkgs.spotifast}/share/applications "$out/share/applications"
      ln -s ${pkgs.spotifast}/share/icons "$out/share/icons"
      ln -s ${pkgs.spotifast}/share/metainfo "$out/share/metainfo"
    '';
    meta = pkgs.spotifast.meta;
  };
in
lib.mkIf (osConfig.andromeda.profiles.desktop.enable && pkgs.stdenv.hostPlatform.isAarch64) {
  home.packages = [ spotifastFhs ];
}
