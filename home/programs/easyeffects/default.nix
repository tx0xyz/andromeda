# EasyEffects: the service is declared here, but its settings (db) and presets
# are written by the GUI, so they are only seeded from this directory when
# missing.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  services.easyeffects.enable = true;

  andromeda.seed.dirs = {
    ".config/easyeffects/db" = ./db;
    ".local/share/easyeffects/input" = ./input;
  };
}
