# Hyprland compositor, started from the Dux Greeter login screen.
# The user config is generated in home/programs/hyprland/.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.desktop.enable {
  programs.hyprland.enable = true;

  # Started by Hyprland (see hyprland.lua) so that session services such as
  # dms.service only run inside Hyprland.
  systemd.user.targets.hyprland-session = {
    description = "Hyprland compositor session";
    unitConfig.ConditionUser = "!@system";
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
