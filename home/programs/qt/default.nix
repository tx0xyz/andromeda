# Qt5/Qt6 and KDE/KF6 theming: Darkly widget style + qt6ct-kde (patched with
# qt6ct-shenanigans.patch for KF6 KColorScheme and KIconEngine support), driven
# directly by matugen's native Material 3 palette independently of DMS.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  transparency = osConfig.andromeda.theme.transparency;
  polarity = osConfig.andromeda.theme.polarity;
  iconThemeName = if polarity == "dark" then "breeze-dark" else "breeze";

  viewPct = builtins.floor (transparency.opacity * 100 + 0.5);
  sidebarPct = lib.max 0 (viewPct - 5);
  chromePct = lib.min 100 (viewPct + 5);

  # Arch AUR qt6ct-kde (0.11): adds KF6::ColorScheme, KF6::ConfigCore,
  # KF6::IconThemes (KIconEngine), and Qt6::QuickControls2 to qt6ct.
  qt6ctKde = pkgs.kdePackages.qt6ct.overrideAttrs (old: {
    pname = "qt6ct-kde";
    patches = (old.patches or [ ]) ++ [ ./qt6ct-shenanigans.patch ];
    buildInputs = (old.buildInputs or [ ]) ++ [
      pkgs.kdePackages.qtdeclarative
      pkgs.kdePackages.kconfig
      pkgs.kdePackages.kcolorscheme
      pkgs.kdePackages.kiconthemes
      pkgs.kdePackages.qqc2-desktop-style
    ];
  });

  m3 = osConfig.andromeda.theme.material.${polarity};
  h = role: m3.${role}.hex;
  r = role: m3.${role}.rgb;

  monoFont = if hasTheme then config.stylix.fonts.monospace.name else "JetBrainsMono Nerd Font";
  sansFont = if hasTheme then config.stylix.fonts.sansSerif.name else "Inter";
  appFontSize = toString (if hasTheme then config.stylix.fonts.sizes.applications else 12);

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
    (h "secondary_container")
    (h "on_secondary_container")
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

  # Shared KDE color sections (exact DMS kcolorscheme.colors layout).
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

  # HM's qt.kde.settings maps nested attrsets to `--group <parent> --group <child>`,
  # whereas renderSection expects flat "[Group][Subgroup]" section headers.
  kdeGlobalsColorSections = builtins.removeAttrs kdeColorSections [ "Colors:Header][Inactive" ] // {
    "Colors:Header" = kdeColorSections."Colors:Header" // {
      Inactive = kdeColorSections."Colors:Header][Inactive";
    };
  };

  themeHash = builtins.hashString "sha256" (
    builtins.toJSON {
      image = lib.optionalString hasTheme "${osConfig.andromeda.theme.image}";
      inherit polarity;
      colors = m3;
    }
  );

  qtctColorSchemeFile = pkgs.writeText "stylix-qtct.conf" qtctColorScheme;
  kcolorSchemeFile = pkgs.writeText "Stylix.colors" kcolorScheme;

  mkQtctSettings = schemeFile: {
    Appearance = {
      style = "Darkly";
      icon_theme = iconThemeName;
      standard_dialogs = "default";
      custom_palette = hasTheme;
    }
    // lib.optionalAttrs hasTheme {
      # Using the store path directly ensures qt{5,6}ct.conf changes whenever the
      # palette changes, triggering qt6ct's QFileSystemWatcher for live reloads.
      color_scheme_path = "${schemeFile}";
    };
    Fonts = {
      fixed = ''"${monoFont},${appFontSize}"'';
      general = ''"${sansFont},${appFontSize}"'';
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
  };

  xdg.dataFile = lib.mkIf hasTheme {
    "color-schemes/Stylix.colors".source = kcolorSchemeFile;
  };

  qt.kde.settings = {
    darklyrc = lib.mkIf transparency.enable {
      Style = {
        DockWidgetDrawFrame = false;
        TransparentDolphinView = true;
        DolphinViewOpacity = viewPct;
        DolphinSidebarOpacity = sidebarPct;
        DisableDolphinUrlNavigatorBackground = true;
        MenuOpacity = chromePct;
        MenuBarOpacity = chromePct;
        ToolBarOpacity = chromePct;
        TabBarOpacity = chromePct;
        OpaqueInactiveWindows = false;
      };
    };

    kdeglobals = {
      Icons.Theme = iconThemeName;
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
      // kdeGlobalsColorSections
    );
  };

  # Live-reload running GTK4 apps on theme change (mirrors DMS matugen.go);
  # KDE/KF6 apps are already notified by HM's qt.kde.settings activation.
  home.activation.themeLiveReload = lib.mkIf hasTheme (
    lib.hm.dag.entryAfter [ "kconfig" "linkGeneration" ] ''
      if [ -z "''${DRY_RUN:-}" ]; then
        hash_file=${lib.escapeShellArg "${config.xdg.cacheHome}/andromeda-theme-hash"}
        prev_hash=""
        if [ -r "$hash_file" ]; then
          IFS= read -r prev_hash < "$hash_file" || true
        fi
        if [ "$prev_hash" != ${lib.escapeShellArg themeHash} ]; then
          bus="''${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
          if [ -S "/run/user/$(id -u)/bus" ] || [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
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
          mkdir -p ${lib.escapeShellArg config.xdg.cacheHome}
          printf '%s\n' ${lib.escapeShellArg themeHash} > "$hash_file"
        fi
      fi
    ''
  );
}
