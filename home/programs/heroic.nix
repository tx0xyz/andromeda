# Heroic Games Launcher (GOG, Epic, Amazon Games).
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  home.packages = [
    (pkgs.heroic.override {
      extraPkgs = pkgs: [
        pkgs.gamemode
        pkgs.mangohud
      ];
    })
  ];
}
