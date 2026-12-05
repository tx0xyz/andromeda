# DMS user config is NOT managed by Nix: DMS rewrites these files itself
# (settings UI, theming, keybind editor). They are only seeded from this
# directory when missing and stay writable afterwards.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  andromeda.seed.dirs = {
    ".config/dms" = ./settings;
    ".config/hypr/dms" = ./hypr;
  };
}
