# Minimal GNOME desktop + Firefox, EN/RU keyboard layout switching.
{ pkgs, ... }:
{
  services.xserver.enable = true;
  services.xserver.xkb.layout = "us,ru";
  services.xserver.xkb.options = "grp:win_space_toggle";

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Trim the default GNOME app bundle down to a minimal set.
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-connections
    gnome-music
    epiphany
    geary
    gnome-characters
    gnome-contacts
    gnome-maps
    gnome-weather
    gnome-clocks
    cheese
    yelp
    tali
    iagno
    hitori
    atomix
  ];

  programs.firefox.enable = true;
}
