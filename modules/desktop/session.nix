# Services the Hyprland session needs that the GNOME desktop used to pull in.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.desktop.enable {
  # Keyboard layouts (Hyprland sets its own kb_layout in home/programs/hyprland/default.nix).
  services.xserver.xkb = {
    layout = lib.mkDefault "us,ru";
    options = lib.mkDefault config.andromeda.keyboard.kbOptions;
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

  # Expose KIO D-Bus helper services (kiod6 / kpasswdserver6 / kssld6 / kioexecd6
  # and kmtpd5) to dbus-broker so Dolphin can prompt for SMB/network credentials
  # and activate KIO daemons outside a KDE Plasma session.
  services.dbus.packages = [
    pkgs.kdePackages.kio
    pkgs.kdePackages.kio-extras
  ];
}
