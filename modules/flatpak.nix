# Flatpak application sandbox.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.flatpak.enable {
  services.flatpak.enable = true;
}
