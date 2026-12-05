# GTK3 and GTK4 theming using native Material 3 tokens from matugen (DMS
# gtk-colors.css layout) with adw-gtk3 and breeze-icons.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  polarity = osConfig.andromeda.theme.polarity;
  isDark = polarity == "dark";
  iconThemeName = if isDark then "breeze-dark" else "breeze";

  m3 = osConfig.andromeda.theme.material.${polarity};
  h = role: m3.${role}.hex;

  gtkCss = ''
    /* Material 3 GTK3/GTK4 colors generated from matugen (DMS gtk-colors.css layout) */
    @define-color destructive_bg_color ${h "error"};
    @define-color destructive_fg_color ${h "on_error"};
    @define-color error_bg_color ${h "error"};
    @define-color error_fg_color ${h "on_error"};
    @define-color accent_color ${h "primary"};
    @define-color accent_fg_color ${h "on_primary"};
    @define-color accent_bg_color ${h "primary"};

    /* Keep Adwaita's view < window < sidebar elevation order */
    @define-color window_bg_color ${h "surface_container"};
    @define-color window_fg_color ${h "on_surface"};
    @define-color view_bg_color ${h "surface_container_low"};
    @define-color view_fg_color ${h "on_surface"};
    @define-color headerbar_bg_color ${h "surface_container"};
    @define-color headerbar_fg_color ${h "on_surface"};
    @define-color sidebar_bg_color ${h "surface_container_high"};
    @define-color sidebar_fg_color ${h "on_surface"};
    @define-color secondary_sidebar_bg_color ${h "surface_container"};
    @define-color secondary_sidebar_fg_color ${h "on_surface"};
    @define-color card_bg_color ${h "surface_container_high"};
    @define-color card_fg_color ${h "on_surface"};
    @define-color overview_bg_color ${h "surface_container_high"};
    @define-color overview_fg_color ${h "on_surface"};
    @define-color popover_bg_color ${h "surface_container_high"};
    @define-color popover_fg_color ${h "on_surface"};
    @define-color dialog_bg_color ${h "surface_container"};
    @define-color dialog_fg_color ${h "on_surface"};

    /* Prevent white flash on unfocused windows */
    @define-color headerbar_backdrop_color @window_bg_color;
    @define-color sidebar_backdrop_color @sidebar_bg_color;
    @define-color theme_unfocused_fg_color @window_fg_color;
    @define-color theme_unfocused_text_color @view_fg_color;
    @define-color theme_unfocused_bg_color @window_bg_color;
    @define-color theme_unfocused_base_color @window_bg_color;
    @define-color theme_unfocused_selected_bg_color @accent_bg_color;
    @define-color theme_unfocused_selected_fg_color @accent_fg_color;

    .navigation-sidebar row:selected,
    .navigation-sidebar child:selected,
    .navigation-sidebar flowboxchild:selected {
      background-color: ${h "secondary_container"};
      color: ${h "on_secondary_container"};
    }
  '';
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  gtk = {
    enable = true;
    theme = {
      name = if isDark then "adw-gtk3-dark" else "adw-gtk3";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = lib.mkDefault iconThemeName;
      package = lib.mkDefault pkgs.kdePackages.breeze-icons;
    };
    font = lib.mkIf hasTheme {
      name = config.stylix.fonts.sansSerif.name;
      size = config.stylix.fonts.sizes.applications;
    };
    gtk3 = {
      extraConfig.gtk-application-prefer-dark-theme = isDark;
      extraCss = lib.mkIf hasTheme gtkCss;
    };
    gtk4 = {
      extraConfig.gtk-application-prefer-dark-theme = isDark;
      extraCss = lib.mkIf hasTheme gtkCss;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = lib.mkDefault (if isDark then "prefer-dark" else "default");
    icon-theme = lib.mkDefault iconThemeName;
  };
}
