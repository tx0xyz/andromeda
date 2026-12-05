# Lutris. The program and GE-Proton are declared here; its library state
# (database, game configs, UI settings) is written by Lutris itself, so it is
# only seeded from this directory when missing.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  programs.lutris = {
    enable = true;
    # The games use the "ge-proton" runner.
    protonPackages = [ pkgs.proton-ge-bin ];
    extraPackages = [
      pkgs.mangohud
      pkgs.gamemode
    ];
  };

  andromeda.seed = {
    files = {
      ".local/share/lutris/lutris.conf" = ./lutris.conf;
      ".local/share/lutris/pga.db" = ./pga.db;
    };
    dirs = {
      ".local/share/lutris/games" = ./games;
      ".local/share/lutris/banners" = ./banners;
      ".local/share/lutris/coverart" = ./coverart;
    };
  };
}
