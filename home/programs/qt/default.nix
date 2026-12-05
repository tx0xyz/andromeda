# Qt5/Qt6 and KDE/KF6 theming: Darkly widget style + qt6ct-kde (patched with
# qt6ct-shenanigans.patch for KF6 KColorScheme and KIconEngine support), driven
# by the Stylix Base16 palette independently of DMS.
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

  # Arch AUR qt6ct-kde (0.11): adds KF6::ColorScheme, KF6::ConfigCore,
  # KF6::IconThemes (KIconEngine), and Qt6::QuickControls2 to qt6ct.
  qt6ctKde = pkgs.kdePackages.qt6ct.overrideAttrs (old: {
    pname = "qt6ct-kde";
    patches = (old.patches or [ ]) ++ [ ./qt6ct-shenanigans.patch ];
    buildInputs = (old.buildInputs or [ ]) ++ [
      pkgs.qt6.qtdeclarative
      pkgs.kdePackages.kconfig
      pkgs.kdePackages.kcolorscheme
      pkgs.kdePackages.kiconthemes
      pkgs.kdePackages.qqc2-desktop-style
    ];
  });

  hex = name: "#${c.${name}}";
  rgb = name: "${c."${name}-rgb-r"},${c."${name}-rgb-g"},${c."${name}-rgb-b"}";

  # Map Stylix Base16 slots to Material 3 UI roles.
  # Avoid ANSI terminal accents (base0C cyan / base0E magenta) for UI highlights
  # and containers — keep surfaces and primary accent cohesive with the wallpaper.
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
    primary_container = "base02";
    secondary = "base02";
    on_secondary = "base05";
    tertiary = "base0D";
    error = "base08";
  };

  h = role: hex m3.${role};
  r = role: rgb m3.${role};

  # Exact DMS qtct-colors.conf [ColorScheme] 21-role lists (for qt5ct fallback).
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
    (h "primary")
    (h "on_surface_variant")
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
    (h "primary")
    (h "on_surface_variant")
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
      ForegroundLink = r "primary";
      ForegroundNegative = r "error";
      ForegroundNeutral = rgb "base0A";
      ForegroundNormal = r fg;
      ForegroundPositive = rgb "base0B";
      ForegroundVisited = r "on_surface_variant";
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

  qtctColorSchemeFile = pkgs.writeText "stylix-qtct.conf" qtctColorScheme;
  kcolorSchemeFile = pkgs.writeText "Stylix.colors" kcolorScheme;

  mkQtctSettings = schemeFile: {
    Appearance = {
      style = "Darkly";
      standard_dialogs = "default";
      custom_palette = hasTheme;
    }
    // lib.optionalAttrs hasTheme {
      # Using the store path directly ensures qt{5,6}ct.conf changes whenever the
      # palette changes, triggering qt6ct's QFileSystemWatcher for live reloads.
      color_scheme_path = "${schemeFile}";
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
    platformTheme = {
      name = "qtct";
      package = lib.mkForce [
        pkgs.libsForQt5.qt5ct
        qt6ctKde
        pkgs.kdePackages.qqc2-desktop-style
      ];
    };
    style = {
      name = "Darkly";
      package = pkgs.darkly;
    };
    qt5ctSettings = mkQtctSettings qtctColorSchemeFile;
    # qt6ct-kde detects .colors files via Qt6CT::isKColorScheme() and enables
    # native KF6 KColorScheme + KIconEngine tinting across Qt6/KDE apps and kioworker.
    qt6ctSettings = mkQtctSettings kcolorSchemeFile;
  };

  # Home Manager's qtct platformTheme defaults QT_QPA_PLATFORMTHEME to "qt5ct"
  # in both shell and systemd user environments, which Qt6 apps/workers ignore.
  home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
  systemd.user.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";

  xdg.configFile = lib.mkIf hasTheme {
    "qt5ct/colors/stylix.conf".source = qtctColorSchemeFile;
    "qt6ct/colors/stylix.conf".source = qtctColorSchemeFile;
  };

  xdg.dataFile = lib.mkIf hasTheme {
    "color-schemes/Stylix.colors".source = kcolorSchemeFile;
  };

  kconfig.kdeglobals = {
    KDE = {
      contrast = 4;
      widgetStyle = "Darkly";
    };
  }
  // lib.optionalAttrs hasTheme (
    {
      General = {
        ColorScheme = "Stylix";
        Name = "Stylix";
      };
      # KF6's KColorSchemeManager reads [UiSettings] ColorScheme to load
      # ~/.local/share/color-schemes/Stylix.colors (required when QT_STYLE_OVERRIDE=Darkly).
      UiSettings.ColorScheme = "Stylix";
    }
    // kdeColorSections
  );

  # Live-reload running KDE/KF6 and GTK4 apps on activation (mirrors DMS matugen.go
  # without depending on DMS or plasma-workspace).
  home.activation.themeLiveReload = lib.mkIf hasTheme (
    lib.hm.dag.entryAfter [ "kconfig" "linkGeneration" ] ''
      bus="''${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
      if [ -S "/run/user/$(id -u)/bus" ] || [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
        DBUS_SESSION_BUS_ADDRESS="$bus" ${pkgs.dbus}/bin/dbus-send --session --type=signal \
          /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:0 int32:0 2>/dev/null || true

        current="$(DBUS_SESSION_BUS_ADDRESS="$bus" ${pkgs.glib}/bin/gsettings get org.gnome.desktop.a11y.interface reduced-motion 2>/dev/null || true)"
        if [ -n "$current" ]; then
          current="''${current#\'}"
          current="''${current%\'}"
          if [ "$current" = "reduce" ]; then toggle="no-preference"; else toggle="reduce"; fi
          DBUS_SESSION_BUS_ADDRESS="$bus" ${pkgs.glib}/bin/gsettings set org.gnome.desktop.a11y.interface reduced-motion "$toggle" 2>/dev/null || true
          sleep 0.1
          DBUS_SESSION_BUS_ADDRESS="$bus" ${pkgs.glib}/bin/gsettings set org.gnome.desktop.a11y.interface reduced-motion "$current" 2>/dev/null || true
        fi
      fi
    ''
  );
}
