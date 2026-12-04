# Heroic Games Launcher (GOG, Epic, Amazon Games).
{ pkgs, ... }:
{
  home.packages = [
    (pkgs.heroic.override {
      extraPkgs = pkgs: [
        pkgs.gamemode
        pkgs.mangohud
      ];
    })
  ];
}
