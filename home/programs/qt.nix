# Qt5/Qt6 and KDE/KF6 theming: Darkly widget style via qt6ct-style, using DMS's
# qtct-colors.conf and kcolorscheme.colors mapping driven by the Stylix Base16 palette.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.profiles.desktop.enable && osConfig.andromeda.theme.image != null;
  c = config.lib.stylix.colors;

  hex = name: "#${c.${name}}";
  rgb = name: "${c."${name}-rgb-r"},${c."${name}-rgb-g"},${c."${name}-rgb-b"}";

  # Map Stylix Base16 slots to DMS Material 3 semantic roles.
  m3 = {
    background = "base00";
    surface = "base00";
    surface_container_low = "base01";
    surface_container = "base01";
    surface_variant = "base02";
    outline = "base03";
    outline_variant = "base02";
    shadow = "base00";
    on_surface = "base05";
    on_surface_variant = "base04";
    primary = "base0D";
    on_primary = "base00";
    primary_container = "base0C";
    secondary = "base0E";
    on_secondary = "base00";
    tertiary = "base0B";
    error = "base08";
  };

  h = role: hex m3.${role};
  r = role: rgb m3.${role};

  # Exact DMS qtct-colors.conf [ColorScheme] 21-role lists.
  activeColors = lib.concatStringsSep ", " [
    (h "on_surface")
    (h "surface")
    (h "surface_container")
    (h "outline")
    (h "surface_variant")
    (h "outline_variant")
    (h "on_surface")
    (h "on_surface")
    (h "on_surface")
    (h "background")
    (h "background")
    (h "shadow")
    (h "primary")
    (h "on_primary")
    (h "secondary")
    (h "secondary")
    (h "surface_container_low")
    (h "surface")
    (h "surface")
    (h "on_surface_variant")
    (h "on_surface_variant")
  ];

  disabledColors = lib.concatStringsSep ", " [
    (h "on_surface_variant")
    (h "surface_variant")
    (h "surface_container")
    (h "outline")
    (h "surface_variant")
    (h "outline_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
    (h "surface_variant")
    (h "surface_variant")
    (h "shadow")
    (h "surface_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
    (h "surface_variant")
    (h "surface_variant")
    (h "surface_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
  ];

  inactiveColors = lib.concatStringsSep ", " [
    (h "on_surface_variant")
    (h "surface")
    (h "surface_container")
    (h "outline")
    (h "surface_variant")
    (h "outline_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
    (h "on_surface_variant")
    (h "surface")
    (h "surface")
    (h "shadow")
    (h "secondary")
    (h "on_secondary")
    (h "secondary")
    (h "secondary")
    (h "surface_container_low")
    (h "surface")
    (h "surface")
    (h "on_surface_variant")
    (h "on_surface_variant")
  ];

  mkKdeSection =
    {
      bg,
      bgAlt,
      fg ? "on_surface",
      fgActive ? "primary",
    }:
    {
      BackgroundAlternate = r bgAlt;
      BackgroundNormal = r bg;
      DecorationFocus = r "primary";
      DecorationHover = r "primary";
      ForegroundActive = r fgActive;
      ForegroundInactive = r "on_surface_variant";
      ForegroundLink = r "tertiary";
      ForegroundNegative = r "error";
      ForegroundNeutral = r "secondary";
      ForegroundNormal = r fg;
      ForegroundPositive = r "tertiary";
      ForegroundVisited = r "secondary";
    };

  # Shared KDE color sections (exact DMS kcolorscheme.colors / qtct-colors.conf layout).
  kdeColorSections = {
    "ColorEffects:Disabled" = {
      Color = r "on_surface_variant";
      ColorAmount = 0;
      ColorEffect = 0;
      ContrastAmount = "0.65";
      ContrastEffect = 1;
      IntensityAmount = "0.1";
      IntensityEffect = 2;
    };
    "ColorEffects:Inactive" = {
      ChangeSelectionColor = true;
      Color = r "outline";
      ColorAmount = "0.025";
      ColorEffect = 2;
      ContrastAmount = "0.1";
      ContrastEffect = 2;
      Enable = false;
      IntensityAmount = 0;
      IntensityEffect = 0;
    };
    "Colors:Button" = mkKdeSection {
      bg = "background";
      bgAlt = "surface";
    };
    "Colors:Complementary" = mkKdeSection {
      bg = "background";
      bgAlt = "surface_container";
    };
    "Colors:Header" = mkKdeSection {
      bg = "surface";
      bgAlt = "background";
    };
    "Colors:Header][Inactive" = mkKdeSection {
      bg = "background";
      bgAlt = "surface";
    };
    "Colors:Selection" = mkKdeSection {
      bg = "primary";
      bgAlt = "primary_container";
      fg = "on_primary";
      fgActive = "on_primary";
    };
    "Colors:Tooltip" = mkKdeSection {
      bg = "surface";
      bgAlt = "background";
    };
    "Colors:View" = mkKdeSection {
      bg = "background";
      bgAlt = "surface_container_low";
    };
    "Colors:Window" = mkKdeSection {
      bg = "background";
      bgAlt = "surface";
    };
    WM = {
      activeBackground = r "surface";
      activeBlend = r "on_surface";
      activeForeground = r "on_surface";
      inactiveBackground = r "background";
      inactiveBlend = r "on_surface_variant";
      inactiveForeground = r "on_surface_variant";
    };
  };

  renderSection =
    name: attrs:
    "[${name}]\n"
    + lib.concatStringsSep "\n" (
      lib.mapAttrsToList (k: v: "${k}=${if lib.isBool v then lib.boolToString v else toString v}") attrs
    );

  renderedKdeSections = lib.concatStringsSep "\n\n" (
    lib.mapAttrsToList renderSection kdeColorSections
  );

  qtctColorScheme = ''
    [ColorScheme]
    active_colors=${activeColors}
    disabled_colors=${disabledColors}
    inactive_colors=${inactiveColors}

    ${renderedKdeSections}
  '';

  kcolorScheme = ''
    [KDE]
    contrast=4

    [General]
    ColorScheme=Stylix
    Name=Stylix

    ${renderedKdeSections}
  '';

  qtctCommon = colorDir: {
    Appearance = {
      style = "Darkly";
      standard_dialogs = "default";
      custom_palette = hasTheme;
    }
    // lib.optionalAttrs hasTheme {
      color_scheme_path = "${config.xdg.configHome}/${colorDir}/colors/stylix.conf";
    };
    Fonts = {
      fixed = ''"JetBrainsMono Nerd Font,12"'';
      general = ''"Google Sans Flex,12"'';
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style = {
      name = "qt6ct-style";
      package = pkgs.darkly;
    };
    qt5ctSettings = qtctCommon "qt5ct";
    qt6ctSettings = qtctCommon "qt6ct";
  };

  xdg.configFile = lib.mkIf hasTheme {
    "qt5ct/colors/stylix.conf".text = qtctColorScheme;
    "qt6ct/colors/stylix.conf".text = qtctColorScheme;
  };

  xdg.dataFile = lib.mkIf hasTheme {
    "color-schemes/Stylix.colors".text = kcolorScheme;
  };

  kconfig.kdeglobals = {
    KDE = {
      contrast = 4;
      widgetStyle = "qt6ct-style";
    };
  }
  // lib.optionalAttrs hasTheme (
    {
      General = {
        ColorScheme = "Stylix";
        Name = "Stylix";
      };
    }
    // kdeColorSections
  );
}
