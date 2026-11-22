# Logitech devices: udev rules plus the tray application as a user service.
{
  programs.solaar = {
    enable = true;
    userService = {
      enable = true;
      window = "hide";
    };
  };
}
