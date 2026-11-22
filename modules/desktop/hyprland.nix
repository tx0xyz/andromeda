# Hyprland compositor, selectable next to GNOME in the display manager.
# The user config is generated in home/programs/hyprland.nix.
{
  programs.hyprland.enable = true;

  # Started by Hyprland (see hyprland.lua) so that session services such as
  # dms.service only run inside Hyprland and not under GNOME.
  systemd.user.targets.hyprland-session = {
    description = "Hyprland compositor session";
    bindsTo = [ "graphical-session.target" ];
    wants = [
      "graphical-session-pre.target"
      "xdg-desktop-autostart.target"
    ];
    after = [ "graphical-session-pre.target" ];
    # XDG autostart apps start once the session is up.
    before = [ "xdg-desktop-autostart.target" ];
  };

  # *.desktop files in /etc/xdg/autostart and ~/.config/autostart become user
  # services through systemd-xdg-autostart-generator.
  xdg.autostart.enable = true;
}
