# DMS user config is merged declaratively on activation (Nix keys always win)
# while keeping the files writable for the GUI. Stylix supplies the custom color
# theme file and merges its reference into settings.json.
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

  themeOverride = {
    currentThemeName = "custom";
    currentThemeCategory = "custom";
    customThemeFile = "${config.xdg.configHome}/dms/stylix-theme.json";
  };
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile."dms/stylix-theme.json" = lib.mkIf hasTheme {
    source = stylixTheme;
  };

  home.activation.dmsSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation =
        if hasTheme then "$dynamic * $static * ${builtins.toJSON themeOverride}" else "$dynamic * $static";
      path = "${config.xdg.configHome}/dms/settings.json";
      staticSettings = ./settings/settings.json;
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
  '';
}
