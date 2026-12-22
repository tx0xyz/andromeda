# Hyprland window and layer rules.
{ lib, osConfig, ... }:
let
  toLua = lib.generators.toLua { };
  windowRule = rule: "hl.window_rule(${toLua rule})";
  layerRule = rule: "hl.layer_rule(${toLua rule})";
  lines = lib.concatStringsSep "\n";
  transparency = osConfig.andromeda.theme.transparency;
  shaderCfg = transparency.shader;
  enableGlassShader = osConfig.andromeda.theme.enable && transparency.enable && shaderCfg.enable;

  windowRules = [
    {
      match.class = "^(org\\.wezfurlong\\.wezterm)$";
      tile = true;
    }
    {
      match.class = "^(org\\.gnome\\.)";
      rounding = 12;
    }
    {
      match.class = "^(gnome-control-center)$";
      tile = true;
    }
    {
      match.class = "^(pavucontrol)$";
      tile = true;
    }
    {
      match.class = "^(nm-connection-editor)$";
      tile = true;
    }
    {
      match.class = "^(org\\.gnome\\.Calculator)$";
      float = true;
    }
    {
      match.class = "^(gnome-calculator)$";
      float = true;
    }
    {
      match.class = "^(galculator)$";
      float = true;
    }
    {
      match.class = "^(blueman-manager)$";
      float = true;
    }
    {
      match.class = "^(org\\.gnome\\.Nautilus)$";
      float = true;
    }
    {
      match.class = "^(xdg-desktop-portal)$";
      float = true;
    }
    {
      match = {
        class = "^(steam)$";
        title = "^(notificationtoasts)";
      };
      no_initial_focus = true;
      pin = true;
    }
    {
      match = {
        class = "^(firefox)$";
        title = "^(Picture-in-Picture)$";
      };
      float = true;
    }
    {
      match.class = "^(zoom)$";
      float = true;
    }
    {
      name = "spotify on third monitor";
      match.class = "spotify";
      workspace = "3 silent";
    }
    {
      name = "obs on third monitor";
      match = {
        class = "com.obsproject.Studio";
        float = false;
      };
      workspace = "3 silent";
    }
    {
      name = "cyberpunk 2077";
      match.title = "^(Cyberpunk 2077.*)$";
      workspace = "9";
      content = "game";
      idle_inhibit = "fullscreen";
      fullscreen_state = 2;
    }
    {
      name = "Extension: (Bitwarden Password Manager)";
      match = {
        class = "zen";
        title = "^(Extension: \\(Bitwarden Password Manager\\).*)$";
      };
      float = true;
    }
    {
      name = "Libreoffice no maximize";
      match.class = "^(libreoffice.*)$";
      suppress_event = "maximize";
    }
    {
      name = "Remmina no maximize";
      match.class = "org.remmina.Remmina";
      suppress_event = "maximize";
    }
    {
      name = "Zen Picture-in-Picture";
      match = {
        class = "zen";
        title = "Picture-in-Picture";
      };
      float = true;
      pin = true;
      size = [
        840
        480
      ];
      move = [
        "(monitor_w - window_w) - 23"
        "(monitor_h - window_h) - 56"
      ];
    }
    {
      name = "IntelliJ IDEA welcome float";
      match.title = "Welcome to IntelliJ IDEA";
      float = true;
      size = [
        800
        600
      ];
    }
    {
      name = "mpv fullscreen idle inhibit";
      match.class = "mpv";
      idle_inhibit = "fullscreen";
    }
    {
      match.class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$";
      float = true;
    }
  ];

  glassShaderRule = {
    name = "Andromeda glass chromakey shader";
    match = {
      fullscreen = false;
      class = "negative:^(${lib.concatStringsSep "|" shaderCfg.excludeClasses})$";
      title = "negative:^(Picture-in-Picture)$";
    };
    "darkwindow:shade" = "andromeda_glass";
  };

  layerRules = [
    {
      match.namespace = "^(quickshell)$";
      no_anim = true;
    }
    {
      match.namespace = "^dms:.*";
      no_anim = true;
    }
  ];
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile."hypr/nix/rules.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/rules.nix); do not edit.
    ${lines (map windowRule windowRules)}
    ${lines (map layerRule layerRules)}
  ''
  + lib.optionalString enableGlassShader ''
    if hl.plugin.darkwindow then
      ${windowRule glassShaderRule}
    end
  '';
}
