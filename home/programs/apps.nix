# Desktop applications without their own configuration.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages =
    with pkgs;
    [
      telegram-desktop
      libreoffice
      kdePackages.ark
      loupe
      intellij-idea
      rider
    ]
    # Native Rust Spotify client for ARM64 hosts (official Spotify in
    # modules/desktop/spotify.nix is x86_64-only).
    ++ lib.optionals pkgs.stdenv.hostPlatform.isAarch64 [ pkgs.spotifast ];
}
