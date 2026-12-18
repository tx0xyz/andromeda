# DMS user config is merged declaratively on activation (Nix keys always win)
# while keeping the files writable for the GUI. Native Material 3 palettes from
# matugen supply the custom color theme file for both dark and light modes.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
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
  };

  staticSettings = jsonFormat.generate "dms-static-settings.json" (
    lib.recursiveUpdate (builtins.fromJSON (builtins.readFile ./settings/settings.json)) osConfig.andromeda.dms.settings
  );
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile."dms/stylix-theme.json" = lib.mkIf hasTheme {
    source = stylixTheme;
  };

  home.activation.dmsSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation =
        if hasTheme then "$dynamic * $static * ${builtins.toJSON themeOverride}" else "$dynamic * $static";
      path = "${config.xdg.configHome}/dms/settings.json";
      inherit staticSettings;
    }}
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      # Keep only plugins declared in Nix while preserving runtime fields (e.g. device IDs).
      jqOperation = "reduce ($static | keys_unsorted[]) as $k ({}; .[$k] = (($dynamic[$k] // {}) * $static[$k]))";
      path = "${config.xdg.configHome}/dms/plugin_settings.json";
      staticSettings = ./settings/plugin_settings.json;
    }}
    ${lib.optionalString hasTheme (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.xdg.stateHome}/dms/session.json";
        staticSettings = jsonFormat.generate "dms-session.json" {
          wallpaperPath = "${osConfig.andromeda.theme.image}";
        };
      }
    )}
  '';
}
