# Dux Modular Shell (DMS) from github:duxlabs-dev/dux-shell.
# The user config (settings, Lua files) is mutable and lives outside Nix, see
# home/programs/dms/.
{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.dms.nixosModules.default
    inputs.dms-plugin-registry.nixosModules.default
  ];

  config = lib.mkIf config.andromeda.profiles.desktop.enable {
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
      enableDynamicTheming = false;
      enableAudioWavelength = true;
      enableCalendarEvents = true;

      lockscreen.securityKey = {
        enable = config.andromeda.profiles.u2f.enable;
        moduleArgs = [
          "authfile=/etc/u2f_keys"
          "nouserok"
          "userpresence=0"
        ];
      };

      plugins = {
        # "Phone Connect"; needs KDE Connect below.
        dankKDEConnect.enable = true;
      };
    };

    # Backend of the Phone Connect plugin (also opens the firewall ports).
    programs.kdeconnect.enable = true;

    # Do not launch the full DMS desktop shell inside system-user greeter sessions (e.g. dms-greeter).
    systemd.user.services.dms.unitConfig.ConditionUser = "!@system";
  };
}
