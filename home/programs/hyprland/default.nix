# Hyprland (Lua config) generated from Nix. The dms/*.lua files it requires are
# owned by DMS, see home/programs/dms/default.nix.
{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # Plugins are built against the nixpkgs Hyprland, replacing hyprpm.

  # hyprglass main follows Hyprland development; releases are pinned in its
  # hyprpm.toml ("hyprland X -> hyprglass vY"). Pick the pin that matches the
  # Hyprland in nixpkgs so a system update keeps working, and fall back to main
  # (with a warning) when no pin exists yet.
  glassPins = lib.concatMap (
    line:
    let
      m = builtins.match "[[:space:]]*\\[\"[0-9a-f]+\", \"([0-9a-f]+)\"],[[:space:]]*# hyprland ([0-9.]+) -> hyprglass v([0-9.]+).*" line;
    in
    lib.optional (m != null) {
      rev = builtins.elemAt m 0;
      hyprland = builtins.elemAt m 1;
      version = builtins.elemAt m 2;
    }
  ) (lib.splitString "\n" (builtins.readFile "${inputs.hyprglass}/hyprpm.toml"));
  glassPin = lib.findFirst (p: p.hyprland == pkgs.hyprland.version) null glassPins;
  glassSrc =
    if glassPin != null then
      builtins.fetchGit {
        url = "https://github.com/hyprnux/hyprglass";
        inherit (glassPin) rev;
      }
    else
      lib.warn "hyprglass has no release pin for Hyprland ${pkgs.hyprland.version}; building main" inputs.hyprglass;
  hyprglass = pkgs.hyprlandPlugins.mkHyprlandPlugin {
    pluginName = "hyprglass";
    version = if glassPin != null then glassPin.version else "main";
    src = glassSrc;
    nativeBuildInputs = [
      pkgs.pkg-config
      pkgs.wayland-scanner
    ];
    buildInputs = [
      pkgs.wayland
      pkgs.pixman
      pkgs.libdrm
    ];
    installPhase = "install -Dm755 hyprglass.so $out/lib/libhyprglass.so";
    meta = {
      description = "Liquid glass effect for Hyprland";
      homepage = "https://github.com/hyprnux/hyprglass";
      license = lib.licenses.mit;
    };
  };
  hyprcapture = pkgs.callPackage "${inputs.hyprcapture}/nix/package.nix" {
    src = inputs.hyprcapture;
  };

  glassLayers = [
    "quickshell"
    "dms:plugins:wallpaperCarousel:precache"
    "dms:plugins:wallpaperCarousel"
    "dms:frame-exclusion"
    "dms:app-launcher"
    "dms:dash"
    "dms:control-center"
    "dms:process-list-popout"
    "dms:desktop-context-menu"
  ];
  toLua = lib.generators.toLua { };
  config = settings: "hl.config(${toLua settings})";
  windowRule = rule: "hl.window_rule(${toLua rule})";
  layerRule = rule: "hl.layer_rule(${toLua rule})";
  bind =
    key: dsp: desc:
    ''hl.bind("${key}", ${dsp}, { description = "${desc}" })'';
  exec = cmd: "hl.dsp.exec_cmd(${toLua cmd})";

  monitor = {
    philips = "desc:Philips Consumer Electronics Company PHL346E2LA UK02237005922";
    rzd = "desc:RZD HDMI NA";
    xya = "desc:XYA AI27AXC 0x00000111";
    ancor = "desc:Ancor Communications Inc PA248 C9LMQS037003";
    mi = "desc:Xiaomi Corporation Mi Monitor 6644260003585";
  };

  # Applied only while the monitor is connected.
  workspaceRules = [
    {
      workspace = "1";
      monitor = monitor.philips;
      default = true;
    }
    {
      workspace = "1";
      monitor = monitor.mi;
      default = true;
    }
    {
      workspace = "1";
      monitor = monitor.rzd;
      default = true;
    }
    {
      workspace = "9";
      monitor = monitor.philips;
    }
    {
      workspace = "9";
      monitor = monitor.mi;
    }
    {
      workspace = "2";
      monitor = monitor.xya;
    }
    {
      workspace = "3";
      monitor = monitor.ancor;
    }
    {
      workspace = "3";
      monitor = monitor.xya;
    }
  ];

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
        title = "^(Extension: (Bitwarden Password Manager).*)$";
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
  ];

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

  animations =
    map
      (leaf: {
        inherit leaf;
        enabled = true;
        speed = 3;
        bezier = "default";
      })
      [
        "windowsIn"
        "windowsOut"
        "fade"
        "border"
      ]
    ++ [
      {
        leaf = "workspaces";
        enabled = true;
        speed = 5;
        bezier = "default";
      }
      {
        leaf = "windowsMove";
        enabled = true;
        speed = 4;
        bezier = "default";
      }
    ];

  binds = [
    (bind "SUPER + E" (exec "dolphin") "Open File Manager")
    (bind "SUPER + T" (exec "Telegram") "Open Telegram")
    (bind "SUPER + D" (exec "vesktop") "Open Vesktop")
    (bind "SUPER + B" (exec "zen-beta") "Open Zen Browser")
    (bind "SUPER + X" ''hl.dsp.layout("togglesplit")'' "Toggle the split of the current window")
    (bind "SUPER + P" "hl.dsp.window.pseudo()" "Toggle pseudo for the current window")
    (bind "SUPER + SHIFT + G" "hl.dsp.group.toggle()" "Group: Toggle")
    (bind "SUPER + SHIFT + TAB" "hl.dsp.group.next()" "Group: Next")
    (bind "SUPER + C" ''hl.dsp.window.float({ action = "toggle" })'' "Window: Float/Tile")
  ];

  lines = lib.concatStringsSep "\n";
in
{
  home.packages = [ hyprcapture ];

  # Editor support for the Lua configs: `hl` is Hyprland's global API, typed by
  # the stubs it installs (lua-language-server) and declared for luacheck.
  xdg.configFile."hypr/.luarc.json".text = builtins.toJSON {
    "$schema" =
      "https://raw.githubusercontent.com/LuaLS/vscode-lua/refs/heads/master/setting/schema.json";
    "runtime-version" = "Lua 5.5";
    "workspace.library" = [ "/run/current-system/sw/share/hypr/stubs/" ];
    "workspace.checkThirdParty" = false;
  };
  xdg.configFile."hypr/.luacheckrc".text = ''
    globals = { "hl" }
  '';

  xdg.configFile."hypr/hyprland.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/default.nix); do not edit.
    ${config { autogenerated = false; }}

    hl.on("hyprland.start", function()
      hl.exec_cmd("dbus-update-activation-environment --systemd --all")
      hl.exec_cmd("systemctl --user start hyprland-session.target")
      hl.exec_cmd("systemctl --user reset-failed dms.service; systemctl --user start dms.service")
    end)

    hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
    hl.env("QT_QPA_PLATFORM", "wayland;xcb")
    hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

    hl.plugin.load("${hyprglass}/lib/libhyprglass.so")
    hl.plugin.load("${hyprcapture}/lib/libhyprcapture.so")

    ${config {
      input = {
        kb_layout = "us,ru";
        kb_options = "grp:caps_toggle";
        repeat_delay = 250;
        repeat_rate = 35;
        numlock_by_default = true;
        follow_mouse = 1;
        touchpad = {
          scroll_factor = 0.3;
          tap_to_click = false;
          natural_scroll = true;
        };
      };
      general = {
        gaps_in = 5;
        gaps_out = 5;
        border_size = 2;
        layout = "dwindle";
      };
      decoration = {
        rounding = 12;
        active_opacity = 1.0;
        inactive_opacity = 1.0;
        shadow = {
          enabled = true;
          range = 30;
          render_power = 4;
          offset = [
            0
            5
          ];
          color = "rgba(00000070)";
        };
      };
      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        vrr = 0;
        middle_click_paste = false;
      };
      dwindle.preserve_split = true;
      master.mfact = 0.5;
      gestures = {
        workspace_swipe_distance = 600;
        workspace_swipe_min_speed_to_force = 60;
        workspace_swipe_cancel_ratio = 0.6;
      };
      group.groupbar = {
        blur = true;
        font_family = "JetBrainsMono Nerd Font Mono";
        font_weight_active = "bold";
        font_weight_inactive = "medium";
        font_size = 16;
        indicator_height = 4;
        indicator_gap = 4;
        gaps_in = 10;
        gaps_out = 4;
        render_titles = true;
      };
      render.direct_scanout = 2;
      # Do not let the compositor scale XWayland (X11) windows: no blurry upscaling
      # on the 1.5x monitor; X11 apps render at native pixels.
      xwayland.force_zero_scaling = true;
      quirks.skip_non_kms_dmabuf_formats = true;
    }}

    hl.device({ name = "logitech-usb-receiver-mouse", sensitivity = -0.8 })

    ${lines (map (a: "hl.animation(${toLua a})") animations)}

    ${lines (map windowRule windowRules)}
    ${lines (map layerRule layerRules)}

    local workspace_rules = ${toLua workspaceRules}
    local function apply_workspace_rules()
      for _, rule in ipairs(workspace_rules) do
        if hl.get_monitor(rule.monitor) ~= nil then
          hl.workspace_rule(rule)
        end
      end
    end
    apply_workspace_rules()
    hl.on("monitor.added", apply_workspace_rules)

    if hl.plugin.hyprglass then
      local hg = hl.plugin.hyprglass
      hg.config({ default_theme = "dark", default_preset = "liquid", layers = { enabled = true } })
      hg.preset("liquid", ${
        toLua {
          inherits = "pomme";
          blur_strength = 1.2;
          noise_strength = 0.05;
          refraction_strength = 0.6;
          chromatic_aberration = 0.3;
          edge_thickness_px = 20;
          edge_height = 30;
          fresnel_reflection = 0.3;
          bevel_strength = 0.5;
          specular_strength = 0.7;
          focus_light = 0.6;
        }
      })
      hl.window_rule({ match = { class = "mpv" }, tag = "+hyprglass_disabled" })
      hl.window_rule({ match = { fullscreen = true }, tag = "+hyprglass_disabled" })
      for _, ns in ipairs(${toLua glassLayers}) do hg.layer(ns) end
    end

    -- Files owned by DMS (seeded from home/programs/dms/hypr)
    require("dms.colors")
    require("dms.outputs")
    require("dms.layout")
    require("dms.cursor")
    require("dms.binds")
    require("dms.binds-user")
    require("dms.windowrules")

    ${lines binds}

    require("dms.input")
  '';
}
