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
lib.mkIf (osConfig.andromeda.profiles.desktop.enable && osConfig.andromeda.theme.image != null) {
  xdg.configFile."hypr/nix/colors.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/colors.nix); do not edit.
    hl.config({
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

    local function themed(key, value)
      local ok, current = pcall(hl.get_config, key)
      if ok and current ~= nil then
        hl.config({ [key] = value })
      end
    end

    themed("decoration.glow.color", "rgba(${c.base0D}ee)")
    themed("decoration.glow.color_inactive", "rgba(${c.base03}ee)")
    themed("decoration.blur.acrylic.tint", "rgba(${c.base0D}14)")
    themed("decoration.blur.aurora.color1", "rgba(${c.base0D}29)")
    themed("decoration.blur.aurora.color2", "rgba(${c.base0E}7a)")
    themed("decoration.blur.fluid_jar.color", "rgba(${c.base0D}cc)")
  '';
}
