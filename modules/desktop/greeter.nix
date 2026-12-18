# Login screen: Dux Greeter (greetd) running inside Hyprland.
{ config, lib, ... }:
let
  user = config.andromeda.user.name;
in
lib.mkIf config.andromeda.profiles.desktop.enable {
  services.displayManager.dux-greeter = {
    enable = true;
    compositor = {
      name = "hyprland";
      customConfig = ''
        hl.env("DMS_RUN_GREETER", "1")
        hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
        hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
        hl.env("HYPRCURSOR_SIZE", "24")
        hl.env("XCURSOR_SIZE", "24")

        ${config.andromeda.monitors.greeterLua}

        hl.config({
          misc = {
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
          },
          render = {
            cm_enabled = true,
          },
        })
      '';
    };
    # Theme, wallpaper and settings are taken from the user's DMS config.
    configHome = config.users.users.${user}.home;
  };

  # greetd has X-RestartIfChanged = false so switches do not kill the active
  # session, which leaves /var/lib/dms-greeter stale after nh os switch (and
  # misses session.json changes made after initial boot). Re-run greetd's
  # preStart sync after Home Manager activation instead.
  systemd.services.dms-greeter-sync = {
    description = "Sync user DMS config and wallpaper to dms-greeter";
    after = [
      "home-manager-${user}.service"
      "systemd-tmpfiles-setup.service"
    ];
    before = [ "greetd.service" ];
    wantedBy = [ "multi-user.target" ];
    partOf = [ "home-manager-${user}.service" ];
    script = config.systemd.services.greetd.preStart;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };
}
