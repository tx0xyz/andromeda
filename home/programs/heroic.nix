# Heroic Games Launcher (GOG, Epic, Amazon Games).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  gamesDir =
    if osConfig.andromeda.gaming.gamesDir != null then
      osConfig.andromeda.gaming.gamesDir
    else
      "${config.home.homeDirectory}/Games";

  heroicSettings = (pkgs.formats.json { }).generate "heroic-config.json" {
    defaultSettings = {
      analyticsOptIn = false;
      enableUpdates = false;
      defaultInstallPath = "${gamesDir}/Heroic";
      defaultWinePrefix = "${gamesDir}/Heroic/Prefixes";
      defaultWinePrefixDir = "${gamesDir}/Heroic/Prefixes";
      winePrefix = "${gamesDir}/Heroic/Prefixes/shared";
      useGameMode = true;
      autoInstallDxvk = true;
      autoInstallVkd3d = true;
      enableEsync = true;
      enableFsync = true;
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  home.packages = [
    (pkgs.heroic.override {
      extraPkgs = pkgs: [
        pkgs.gamemode
        pkgs.mangohud
      ];
    })
  ];

  home.activation.heroicConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.xdg.configHome}/heroic/config.json";
      staticSettings = heroicSettings;
    }
  );
}
