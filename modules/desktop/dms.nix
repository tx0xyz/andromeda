# Dux Modular Shell (DMS) from github:duxlabs-dev/dux-shell.
# The user side lives in home/programs/dms/.
{ inputs, ... }:
{
  imports = [ inputs.dms.nixosModules.default ];

  programs.dank-material-shell = {
    enable = true;
    systemd = {
      enable = true;
      restartIfChanged = true;
    };
    # Only run inside Hyprland, not GNOME.
    systemd.target = "hyprland-session.target";

    enableSystemMonitoring = true;
    enableVPN = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = true;

    # FIDO2 unlock for the lock screen (key registered with pamu2fcfg).
    lockscreen.securityKey.enable = true;
  };
}
