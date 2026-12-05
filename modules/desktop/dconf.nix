# Needed by GTK/GNOME-style applications such as EasyEffects.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.desktop.enable {
  programs.dconf.enable = true;
}
