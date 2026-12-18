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

  jsonFormat = pkgs.formats.json { };

  heroicSettings = jsonFormat.generate "heroic-config.json" {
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

  # Cyberpunk 2077 (GOG appName 1423049311): enable native Wine-Wayland HDR.
  # GE-Proton11+ requires PROTON_FORCE_HDR=1 (sets WAYLANDDRV_FORCE_HDR=1 +
  # DXVK_HDR=1) so Wine-Wayland exposes HDR to DXGI while Hyprland keeps the
  # desktop in SDR under render.cm_auto_hdr. Note: `enviromentOptions` is
  # Heroic's upstream key spelling.
  cyberpunkAppId = "1423049311";
  cyberpunkConfigPath = "${config.xdg.configHome}/heroic/GamesConfig/${cyberpunkAppId}.json";
  cyberpunkSettings = jsonFormat.generate "heroic-cyberpunk-config.json" {
    ${cyberpunkAppId} = {
      enableWineWayland = true;
      enableHDR = true;
      enviromentOptions = [
        {
          key = "PROTON_FORCE_HDR";
          value = "1";
        }
      ];
    };
  };

  # Preserve other enviromentOptions (e.g. WINEDLLOVERRIDES for mods) while
  # deduplicating variables already exported by enableWineWayland / enableHDR.
  cyberpunkJqOperation = ''
    ($static["${cyberpunkAppId}"].enviromentOptions | map(.key)) as $staticKeys |
    ($dynamic * $static) |
    .["${cyberpunkAppId}"].enviromentOptions = (
      (($dynamic["${cyberpunkAppId}"].enviromentOptions // [])
        | map(select(.key as $k | ($k != "PROTON_ENABLE_WAYLAND") and ($k != "PROTON_ENABLE_HDR") and ((any($staticKeys[]; . == $k)) | not))))
      + $static["${cyberpunkAppId}"].enviromentOptions
    )
  '';
in
lib.mkIf (osConfig.andromeda.profiles.gaming.enable && pkgs.stdenv.hostPlatform.isx86_64) {
  home.packages = [
    (pkgs.heroic.override {
      extraPkgs = pkgs: [
        pkgs.gamemode
        pkgs.mangohud
      ];
    })
  ];

  home.activation.heroicConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.xdg.configHome}/heroic/config.json";
      staticSettings = heroicSettings;
    }}
    if [ -f ${lib.escapeShellArg cyberpunkConfigPath} ]; then
      ${lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = cyberpunkJqOperation;
        path = cyberpunkConfigPath;
        staticSettings = cyberpunkSettings;
      }}
    fi
  '';
}
