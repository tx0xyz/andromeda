# Zathura document viewer (PDF, EPUB, DjVu, PS, CBZ/CBR) with Material 3 colors.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  transparency = osConfig.andromeda.theme.transparency;
  polarity = osConfig.andromeda.theme.polarity;
  m3 = osConfig.andromeda.theme.material.${polarity};
  h = role: m3.${role}.hex;
  rgba = role: alpha: "rgba(${m3.${role}.rgb},${toString alpha})";
  bg = role: if transparency.enable then rgba role transparency.opacity else h role;
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.zathura = {
    enable = true;
    options = {
      selection-clipboard = "clipboard";
      adjust-open = "best-fit";
      window-title-basename = true;
      statusbar-home-tilde = true;
      scroll-step = 80;
      guioptions = "sv";
      recolor = true;
      recolor-keephue = true;
    }
    // lib.optionalAttrs hasTheme {
      font = "${config.stylix.fonts.monospace.name} ${toString config.stylix.fonts.sizes.applications}";
      default-bg = bg "surface_container_lowest";
      default-fg = h "on_surface";
      statusbar-bg = bg "surface_container";
      statusbar-fg = h "on_surface_variant";
      inputbar-bg = bg "surface_container_high";
      inputbar-fg = h "on_surface";
      notification-bg = h "surface_container_high";
      notification-fg = h "on_surface";
      notification-error-bg = h "error_container";
      notification-error-fg = h "on_error_container";
      notification-warning-bg = h "tertiary_container";
      notification-warning-fg = h "on_tertiary_container";
      completion-bg = h "surface_container";
      completion-fg = h "on_surface";
      completion-group-bg = h "surface_container_low";
      completion-group-fg = h "primary";
      completion-highlight-bg = h "primary";
      completion-highlight-fg = h "on_primary";
      index-bg = h "surface_container_lowest";
      index-fg = h "on_surface";
      index-active-bg = h "primary";
      index-active-fg = h "on_primary";
      render-loading-bg = h "surface_container_lowest";
      render-loading-fg = h "on_surface_variant";
      highlight-color = rgba "secondary" 0.45;
      highlight-active-color = rgba "primary" 0.55;
      recolor-lightcolor = bg "surface_container_lowest";
      recolor-darkcolor = h "on_surface";
    };
  };
}
