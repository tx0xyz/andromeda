# Hyprland plugins built against nixpkgs Hyprland (replaces hyprpm).
{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  enableHyprglass = false;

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
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ hyprcapture ];

  xdg.configFile."hypr/nix/plugins.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/plugins.nix); do not edit.
    hl.plugin.load("${hyprcapture}/lib/libhyprcapture.so")
  ''
  + lib.optionalString enableHyprglass ''

    hl.plugin.load("${hyprglass}/lib/libhyprglass.so")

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
  '';
}
