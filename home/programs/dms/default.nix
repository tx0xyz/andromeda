# DMS settings.json is strictly declarative (force-linked from the Nix store).
# plugin_settings.json (KDE Connect paired device state) and session.json
# (wallpaperPath + runtime launcher/widget state) are merged on activation
# while keeping runtime fields writable.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  dmsCfg = osConfig.andromeda.dms;
  baseSettings = import ./settings.nix;
  jsonFormat = pkgs.formats.json { };

  mkDmsTheme = m3: {
    name = "Stylix";
    primary = m3.primary.hex;
    primaryText = m3.on_primary.hex;
    primaryContainer = m3.primary_container.hex;
    secondary = m3.secondary.hex;
    surface = m3.surface.hex;
    surfaceText = m3.on_surface.hex;
    surfaceVariant = m3.surface_variant.hex;
    surfaceVariantText = m3.on_surface_variant.hex;
    surfaceTint = m3.primary.hex;
    background = m3.background.hex;
    backgroundText = m3.on_background.hex;
    outline = m3.outline.hex;
    surfaceContainer = m3.surface_container.hex;
    surfaceContainerHigh = m3.surface_container_high.hex;
    surfaceContainerHighest = m3.surface_container_highest.hex;
    error = m3.error.hex;
    warning = m3.tertiary.hex;
    info = m3.primary.hex;
  };

  stylixTheme = jsonFormat.generate "dms-stylix-theme.json" {
    dark = mkDmsTheme osConfig.andromeda.theme.material.dark;
    light = mkDmsTheme osConfig.andromeda.theme.material.light;
  };

  themeOverride = {
    currentThemeName = "custom";
    currentThemeCategory = "custom";
    customThemeFile = "${config.xdg.configHome}/dms/stylix-theme.json";
    iconThemeDark = osConfig.stylix.icons.dark;
    iconThemeLight = osConfig.stylix.icons.light;
    cursorSettings = {
      theme = osConfig.stylix.cursor.name;
      size = osConfig.stylix.cursor.size;
    };
  };

  baseWithHost = lib.recursiveUpdate (
    baseSettings
    // {
      enableU2f = osConfig.andromeda.profiles.u2f.enable;
      enableFprint = osConfig.services.fprintd.enable;
      barConfigs = [
        (lib.recursiveUpdate (builtins.head baseSettings.barConfigs) dmsCfg.barOverrides)
      ]
      ++ builtins.tail baseSettings.barConfigs;
      controlCenterWidgets = map (
        w:
        if (w.id or null) == "brightnessSlider" && dmsCfg.brightnessDevice != null then
          w // { deviceName = dmsCfg.brightnessDevice; }
        else
          w
      ) baseSettings.controlCenterWidgets;
    }
  ) dmsCfg.settings;

  finalSettings = lib.recursiveUpdate baseWithHost (lib.optionalAttrs hasTheme themeOverride);

  sessionStaticSettings =
    lib.optionalAttrs hasTheme {
      wallpaperPath = "${osConfig.andromeda.theme.image}";
      wallpaperPathDark = "${osConfig.andromeda.theme.image}";
      wallpaperPathLight = "${osConfig.andromeda.theme.image}";
    }
    // lib.optionalAttrs (dmsCfg.lockScreenPositions != { }) {
      desktopWidgetInstancePositions = dmsCfg.lockScreenPositions;
    };

  pluginSettings = jsonFormat.generate "dms-plugin-settings.json" {
    dankKDEConnect = {
      enabled = true;
      scanSubdirectories = false;
      showDevicePlaceholder = true;
      showOngoingMedia = true;
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile = {
    "dms/stylix-theme.json" = lib.mkIf hasTheme {
      source = stylixTheme;
    };
    # Strictly declarative; force = true restores the symlink if Quickshell's
    # atomicWrites replaces it after a GUI change.
    "dms/settings.json" = {
      source = jsonFormat.generate "dms-settings.json" finalSettings;
      force = true;
    };
  };

  home.activation.dmsSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      # Keep only plugins declared in Nix while preserving runtime fields (e.g. device IDs).
      jqOperation = "reduce ($static | keys_unsorted[]) as $k ({}; .[$k] = (($dynamic[$k] // {}) * $static[$k]))";
      path = "${config.xdg.configHome}/dms/plugin_settings.json";
      staticSettings = pluginSettings;
    }}
    ${lib.optionalString (sessionStaticSettings != { }) (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.xdg.stateHome}/dms/session.json";
        staticSettings = jsonFormat.generate "dms-session.json" sessionStaticSettings;
      }
    )}
  '';
}
