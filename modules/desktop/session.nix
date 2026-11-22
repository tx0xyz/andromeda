# Services the Hyprland session needs that the GNOME desktop used to pull in.
{ pkgs, ... }:
{
  # Keyboard layouts (Hyprland sets its own kb_layout in home/programs/hyprland.nix).
  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:win_space_toggle";
  };

  # File chooser and other desktop portals next to the Hyprland one.
  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.hyprland.default = [
      "hyprland"
      "gtk"
    ];
  };

  # Used by DMS (battery/devices) and by file managers to mount drives.
  services.upower.enable = true;
  services.udisks2.enable = true;
  # Trash, MTP and network locations in GTK file dialogs.
  services.gvfs.enable = true;

  programs.firefox.enable = true;
}
