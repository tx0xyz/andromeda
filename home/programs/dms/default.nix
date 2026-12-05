# DMS user config is seeded when missing and stays writable for the GUI.
# Stylix supplies the custom color theme file and merges its reference into
# settings.json on activation.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.profiles.desktop.enable && osConfig.andromeda.theme.image != null;
  jsonFormat = pkgs.formats.json { };

  stylixTheme =
    let
      theme = with config.lib.stylix.colors.withHashtag; {
        name = "Stylix";
        primary = base0D;
        primaryText = base00;
        primaryContainer = base0C;
        secondary = base0E;
        surface = base01;
        surfaceText = base05;
        surfaceVariant = base02;
        surfaceVariantText = base04;
        surfaceTint = base0D;
        background = base00;
        backgroundText = base05;
        outline = base03;
        surfaceContainer = base01;
        surfaceContainerHigh = base02;
        surfaceContainerHighest = base03;
        error = base08;
        warning = base0A;
        info = base0C;
      };
    in
    jsonFormat.generate "dms-stylix-theme.json" {
      dark = theme;
      light = theme;
    };

  themeOverride = jsonFormat.generate "dms-stylix-settings.json" {
    currentThemeName = "custom";
    currentThemeCategory = "custom";
    customThemeFile = "${config.xdg.configHome}/dms/stylix-theme.json";
  };
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  andromeda.seed.dirs = {
    ".config/dms" = ./settings;
    ".config/hypr/dms" = ./hypr;
  };

  xdg.configFile."dms/stylix-theme.json" = lib.mkIf hasTheme {
    source = stylixTheme;
  };

  home.activation.dmsStylixTheme = lib.mkIf hasTheme (
    lib.hm.dag.entryAfter [ "writeBoundary" "andromedaSeed" ] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.xdg.configHome}/dms/settings.json";
        staticSettings = themeOverride;
      }
    )
  );
}
