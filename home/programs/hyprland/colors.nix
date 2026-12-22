# Hyprland colors generated from Stylix Base16 palette (replaces dms.colors).
{
  config,
  lib,
  osConfig,
  ...
}:
let
  c = config.lib.stylix.colors;
in
lib.mkIf osConfig.andromeda.theme.enable {
  xdg.configFile."hypr/nix/colors.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/colors.nix); do not edit.
    hl.config({
      decoration = {
        blur = {
          acrylic = {
            tint = "rgba(${c.base0D}14)",
          },
        },
      },
      general = {
        col = {
          active_border = "rgb(${c.base0D})",
          inactive_border = "rgb(${c.base03})",
        },
      },
      group = {
        col = {
          border_active = "rgb(${c.base0D})",
          border_inactive = "rgb(${c.base03})",
          border_locked_active = "rgb(${c.base08})",
          border_locked_inactive = "rgb(${c.base03})",
        },
        groupbar = {
          col = {
            active = "rgb(${c.base0D})",
            inactive = "rgb(${c.base03})",
            locked_active = "rgb(${c.base08})",
            locked_inactive = "rgb(${c.base03})",
          },
        },
      },
    })
  '';
}
