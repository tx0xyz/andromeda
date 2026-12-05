# Qt5/Qt6 and KDE/KF6 theming: Darkly widget style + Stylix Base16 palette.
# Replaces Stylix's default Kvantum target (which leaves qt6ct color_scheme_path
# unset and breaks contrast in Dolphin/KDE apps).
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

  argb = name: "#ff${c.${name}}";
  rgb = name: "${c."${name}-rgb-r"},${c."${name}-rgb-g"},${c."${name}-rgb-b"}";

  # 22 QPalette::ColorRole entries for qt5ct/qt6ct [ColorScheme].
  mkPalette =
    {
      fg,
      highlight,
      highlightFg,
    }:
    lib.concatStringsSep ", " [
      (argb fg) # WindowText
      (argb "base01") # Button
      (argb "base02") # Light
      (argb "base02") # Midlight
      (argb "base00") # Dark
      (argb "base01") # Mid
      (argb fg) # Text
      (argb "base07") # BrightText
      (argb fg) # ButtonText
      (argb "base00") # Base
      (argb "base00") # Window
      (argb "base00") # Shadow
      (argb highlight) # Highlight
      (argb highlightFg) # HighlightedText
      (argb "base0D") # Link
      (argb "base0E") # LinkVisited
      (argb "base01") # AlternateBase
      (argb "base00") # NoRole
      (argb "base01") # ToolTipBase
      (argb "base05") # ToolTipText
      (argb "base04") # PlaceholderText
      (argb "base0D") # Accent (Qt 6.6+)
    ];

  qtctColorScheme = ''
    [ColorScheme]
    active_colors=${
      mkPalette {
        fg = "base05";
        highlight = "base0D";
        highlightFg = "base00";
      }
    }
    disabled_colors=${
      mkPalette {
        fg = "base03";
        highlight = "base02";
        highlightFg = "base04";
      }
    }
    inactive_colors=${
      mkPalette {
        fg = "base05";
        highlight = "base02";
        highlightFg = "base05";
      }
    }
  '';

  mkKdeColors =
    {
      bg ? "base00",
      bgAlt ? "base01",
      fg ? "base05",
      fgActive ? "base0D",
    }:
    {
      BackgroundNormal = rgb bg;
      BackgroundAlternate = rgb bgAlt;
      ForegroundNormal = rgb fg;
      ForegroundInactive = rgb "base04";
      ForegroundActive = rgb fgActive;
      ForegroundLink = rgb "base0D";
      ForegroundVisited = rgb "base0E";
      ForegroundNegative = rgb "base08";
      ForegroundNeutral = rgb "base0A";
      ForegroundPositive = rgb "base0B";
      DecorationFocus = rgb "base0D";
      DecorationHover = rgb "base0D";
    };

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

  kconfig.kdeglobals = {
    KDE.widgetStyle = "qt6ct-style";
  }
  // lib.optionalAttrs hasTheme {
    General = {
      ColorScheme = "Stylix";
      Name = "Stylix";
    };
    "Colors:Window" = mkKdeColors { };
    "Colors:View" = mkKdeColors { };
    "Colors:Button" = mkKdeColors {
      bg = "base01";
      bgAlt = "base02";
    };
    "Colors:Header" = mkKdeColors { };
    "Colors:Header][Inactive" = mkKdeColors { };
    "Colors:Tooltip" = mkKdeColors {
      bg = "base01";
      bgAlt = "base02";
    };
    "Colors:Complementary" = mkKdeColors { };
    "Colors:Selection" = mkKdeColors {
      bg = "base0D";
      bgAlt = "base02";
      fg = "base00";
      fgActive = "base00";
    };
    WM = {
      activeBackground = rgb "base00";
      activeBlend = rgb "base05";
      activeForeground = rgb "base05";
      inactiveBackground = rgb "base00";
      inactiveBlend = rgb "base04";
      inactiveForeground = rgb "base04";
    };
  };
}
