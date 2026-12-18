# Declarative Steam theming via Millennium and Adwaita-for-Steam, using
# Andromeda's native Material 3 palettes from matugen when theming is enabled.
{
  config,
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  polarity = osConfig.andromeda.theme.polarity;
  dark = osConfig.andromeda.theme.material.dark;
  light = osConfig.andromeda.theme.material.light;
  m3 = osConfig.andromeda.theme.material.${polarity};
  ld = role: "light-dark(${light.${role}.hex}, ${dark.${role}.hex})";
  colorScheme = if polarity == "light" then "Light" else "Dark";
  themeName = "Adwaita-for-Steam";

  andromedaColorCss = pkgs.writeText "adwaita-andromeda.css" ''
    /* Material 3 palette for Adwaita-for-Steam generated from matugen */
    :root {
      --adw-accent-bg-light: ${light.primary.hex} !important;
      --adw-accent-bg-dark: ${dark.primary.hex} !important;
      --adw-accent-bg: ${ld "primary"} !important;
      --adw-accent-fg: ${ld "on_primary"} !important;
      --adw-accent: ${ld "primary"} !important;

      --adw-destructive-bg-light: ${light.error.hex} !important;
      --adw-destructive-bg-dark: ${dark.error.hex} !important;
      --adw-destructive-fg: ${ld "on_error"} !important;

      --adw-success-bg-light: var(--adw-green-4) !important;
      --adw-success-bg-dark: var(--adw-green-5) !important;
      --adw-success-fg: #ffffff !important;

      --adw-warning-bg-light: var(--adw-yellow-5) !important;
      --adw-warning-bg-dark: #cd9309 !important;
      --adw-warning-fg: rgba(0, 0, 0, 0.8) !important;

      --adw-error-bg-light: ${light.error.hex} !important;
      --adw-error-bg-dark: ${dark.error.hex} !important;
      --adw-error-fg: ${ld "on_error"} !important;

      /* Keep Adwaita's view < window < sidebar elevation order (mirrors home/programs/gtk.nix) */
      --adw-window-bg: ${ld "surface_container"} !important;
      --adw-window-fg: ${ld "on_surface"} !important;

      --adw-view-bg: ${ld "surface_container_low"} !important;
      --adw-view-fg: ${ld "on_surface"} !important;

      --adw-headerbar-bg: ${ld "surface_container"} !important;
      --adw-headerbar-fg: ${ld "on_surface"} !important;
      --adw-headerbar-backdrop: ${ld "surface_container"} !important;
      --adw-headerbar-shade: light-dark(rgba(0, 0, 6, 0.12), rgba(0, 0, 6, 0.36)) !important;
      --adw-headerbar-darker-shade: light-dark(rgba(0, 0, 6, 0.12), rgba(0, 0, 12, 0.9)) !important;

      --adw-sidebar-bg: ${ld "surface_container_high"} !important;
      --adw-sidebar-fg: ${ld "on_surface"} !important;
      --adw-sidebar-backdrop: ${ld "surface_container"} !important;
      --adw-sidebar-shade: light-dark(rgba(0, 0, 6, 0.07), rgba(0, 0, 6, 0.25)) !important;

      --adw-secondary-sidebar-bg: ${ld "surface_container"} !important;
      --adw-secondary-sidebar-fg: ${ld "on_surface"} !important;
      --adw-secondary-sidebar-backdrop: ${ld "surface_container_low"} !important;
      --adw-secondary-sidebar-shade: light-dark(rgba(0, 0, 6, 0.07), rgba(0, 0, 6, 0.25)) !important;

      --adw-card-bg: ${ld "surface_container_high"} !important;
      --adw-card-fg: ${ld "on_surface"} !important;
      --adw-card-shade: light-dark(rgba(0, 0, 6, 0.07), rgba(0, 0, 6, 0.36)) !important;

      --adw-dialog-bg: ${ld "surface_container"} !important;
      --adw-dialog-fg: ${ld "on_surface"} !important;

      --adw-popover-bg: ${ld "surface_container_high"} !important;
      --adw-popover-fg: ${ld "on_surface"} !important;
      --adw-popover-shade: light-dark(rgba(0, 0, 6, 0.07), rgba(0, 0, 6, 0.25)) !important;

      --adw-thumbnail-bg: ${ld "surface_container_highest"} !important;
      --adw-thumbnail-fg: ${ld "on_surface"} !important;

      --adw-shade: light-dark(rgba(0, 0, 6, 0.07), rgba(0, 0, 6, 0.25)) !important;

      --adw-banner: ${ld "outline"} !important;

      --adw-user-offline: ${ld "outline"} !important;
      --adw-user-online: ${ld "primary"} !important;
      --adw-user-ingame: light-dark(var(--adw-green-3), var(--adw-green-1)) !important;
    }
  '';

  adwaitaTheme =
    pkgs.runCommand "adwaita-for-steam"
      {
        nativeBuildInputs = [ pkgs.jq ];
      }
      ''
        mkdir -p "$out"
        cp -r ${inputs.adwaita-for-steam}/. "$out/"
        chmod -R u+w "$out"
        rm -rf "$out/.git"

        ${lib.optionalString hasTheme ''
          mkdir -p "$out/adwaita/colorthemes/andromeda"
          cp ${andromedaColorCss} "$out/adwaita/colorthemes/andromeda/andromeda.css"

          jq '.Conditions."Color theme".values = ({
            "Andromeda": {
              "TargetCss": {
                "affects": [".*"],
                "src": "adwaita/colorthemes/andromeda/andromeda.css"
              }
            }
          } + .Conditions."Color theme".values)' "$out/skin.json" > "$out/skin.json.tmp"
          mv "$out/skin.json.tmp" "$out/skin.json"
        ''}
      '';

  millenniumSettings = (pkgs.formats.json { }).generate "millennium-config.json" {
    general = {
      injectJavascript = true;
      injectCSS = true;
      checkForMillenniumUpdates = false;
    }
    // lib.optionalAttrs hasTheme {
      accentColor = m3.primary.hex;
    };
    themes = {
      activeTheme = themeName;
      allowedStyles = true;
      allowedScripts = true;
      conditions.${themeName} = {
        "Color theme" = if hasTheme then "Andromeda" else "Adwaita";
        "Color scheme" = colorScheme;
        "Accent color" = "Theme default";
        "Font" = "System";
        "Window controls theme" = "Adwaita (GNOME)";
        "Window controls layout" = "Adwaita";
      };
    };
  };
in
lib.mkIf (osConfig.andromeda.profiles.gaming.enable && pkgs.stdenv.hostPlatform.isx86_64) {
  # Millennium resolves themes via ~/.steam/steam/millennium/themes (symlinked to ~/.local/share/Steam).
  xdg.dataFile."Steam/millennium/themes/${themeName}".source = adwaitaTheme;

  # Merge Nix-declared Millennium settings while keeping GUI changes writable.
  home.activation.millenniumConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.xdg.configHome}/millennium/config.json";
      staticSettings = millenniumSettings;
    }}
  '';
}
