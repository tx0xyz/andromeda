# Dux Modular Shell (DMS) from github:duxlabs-dev/dux-shell.
# The user config (settings, Lua files) is mutable and lives outside Nix, see
# home/programs/dms/.
{ inputs, ... }:
{
  imports = [
    inputs.dms.nixosModules.default
    inputs.dms-plugin-registry.nixosModules.default
  ];

  programs.dank-material-shell = {
    enable = true;
    systemd = {
      enable = true;
      restartIfChanged = true;
      # Only run inside the Hyprland session.
      target = "hyprland-session.target";
    };

    enableSystemMonitoring = true;
    enableVPN = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = true;

    plugins = {
      wallpaperCarousel.enable = true;
      # "Phone Connect"; needs KDE Connect below.
      dankKDEConnect.enable = true;
    };
  };

  # Backend of the Phone Connect plugin (also opens the firewall ports).
  programs.kdeconnect.enable = true;
}
