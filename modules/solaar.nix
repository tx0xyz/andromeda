# Logitech devices: udev rules plus the tray application as a user service.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.solaar.enable {
  programs.solaar = {
    enable = true;
    userService = {
      enable = true;
      window = "hide";
    };
  };
}
