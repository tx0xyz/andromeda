# Login screen: Dux Greeter (greetd) running inside Hyprland. It replaces GDM;
# GNOME stays selectable as a session.
{ config, ... }:
{
  services.displayManager.dux-greeter = {
    enable = true;
    compositor = {
      name = "hyprland";
      # Same greeter compositor config as on Arch (/etc/greetd/hypr.lua).
      customConfig = ''
        hl.env("DMS_RUN_GREETER", "1")
        hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
        hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
        hl.env("HYPRCURSOR_SIZE", "24")
        hl.env("XCURSOR_SIZE", "24")

        hl.monitor({ output = "desc:RZD HDMI NA", mode = "1920x1200@143.997", position = "720x0", scale = 1, vrr = 1 })
        hl.monitor({ output = "desc:Ancor Communications Inc PA248 C9LMQS037003", mode = "1920x1200@59.950", position = "0x0", scale = 1 })
        hl.monitor({ output = "desc:Philips Consumer Electronics Company PHL346E2LA UK02237005922", mode = "3440x1440@100.000", position = "3760x255", scale = 1 })
        hl.monitor({ output = "desc:XYA AI27AXC 0x00000111", mode = "3840x2160@75.000", position = "1200x255", scale = 1.5 })
        hl.monitor({ output = "desc:Xiaomi Corporation Mi Monitor 6644260003585", mode = "2560x1440@240.001", position = "3760x255", scale = 1, vrr = 2 })
        hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

        hl.config({
          misc = {
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
          },
        })
      '';
    };
    # Theme, wallpaper and settings are taken from the user's DMS config.
    configHome = config.users.users.nyxiz.home;
  };

  # greetd stacks the `login` PAM service, so the password + key policy from
  # modules/security/u2f.nix applies to the greeter as well.
}
