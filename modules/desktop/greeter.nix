# Login screen: Dux Greeter (greetd) running inside Hyprland.
{ config, lib, ... }:
let
  user = config.andromeda.user.name;
  hasTheme = config.andromeda.theme.enable;
  cursorName = if hasTheme then config.stylix.cursor.name else "Bibata-Modern-Classic";
  cursorSize = if hasTheme then toString config.stylix.cursor.size else "24";
  toLua = lib.generators.toLua { };
  keyboardDeviceLines = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: kb_options:
      "hl.device(${
        toLua {
          inherit name kb_options;
          kb_layout = "us,ru";
        }
      })"
    ) config.andromeda.keyboard.deviceKbOptions
  );
in
lib.mkIf config.andromeda.profiles.desktop.enable {
  services.displayManager.dux-greeter = {
    enable = true;
    compositor = {
      name = "hyprland";
      customConfig = ''
        hl.env("DMS_RUN_GREETER", "1")
        hl.env("HYPRCURSOR_THEME", "${cursorName}")
        hl.env("XCURSOR_THEME", "${cursorName}")
        hl.env("HYPRCURSOR_SIZE", "${cursorSize}")
        hl.env("XCURSOR_SIZE", "${cursorSize}")

        ${config.andromeda.monitors.greeterLua}

        hl.config({
          input = {
            kb_layout = "us,ru",
            kb_options = "${config.andromeda.keyboard.kbOptions}",
          },
          misc = {
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
          },
          render = {
            cm_enabled = true,
          },
        })
        ${lib.optionalString (keyboardDeviceLines != "") ("\n" + keyboardDeviceLines)}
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
    partOf = [ "home-manager-${user}.service" ];
    script = config.systemd.services.greetd.preStart;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };
}
