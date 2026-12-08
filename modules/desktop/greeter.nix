# Login screen: Dux Greeter (greetd) running inside Hyprland.
{ config, lib, ... }:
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
    configHome = config.users.users.${config.andromeda.user.name}.home;
  };
}
