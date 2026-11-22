# Hyprland compositor, selectable next to GNOME in the display manager.
# The user config is generated in home/programs/hyprland.nix.
{
  programs.hyprland.enable = true;

  # Started by Hyprland (see hyprland.lua) so that session services such as
  # dms.service only run inside Hyprland and not under GNOME.
  systemd.user.targets.hyprland-session = {
    description = "Hyprland compositor session";
    bindsTo = [ "graphical-session.target" ];
    wants = [ "graphical-session-pre.target" ];
    after = [ "graphical-session-pre.target" ];
  };
}
