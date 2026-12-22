# Custom Hypr-DarkWindow GLSL chromakey shader keyed to Material 3 surface tones
# (and dark neutral backgrounds in dark mode) so apps without native transparency
# get blurred see-through backgrounds with crisp foreground text.
{
  lib,
  osConfig,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  polarity = osConfig.andromeda.theme.polarity;
  transparency = osConfig.andromeda.theme.transparency;
  shaderCfg = transparency.shader;
  enabled =
    osConfig.andromeda.profiles.desktop.enable && hasTheme && transparency.enable && shaderCfg.enable;

  m3 = osConfig.andromeda.theme.material.${polarity};
  surfaceRoles = [
    "background"
    "surface_container_lowest"
    "surface_container_low"
    "surface_container"
    "surface"
    "surface_container_high"
  ];

  toGlslVec3 =
    rgbStr:
    let
      parts = lib.splitString "," rgbStr;
      norm = s: builtins.toString ((lib.toInt (lib.trim s)) / 255.0);
    in
    "vec3(${norm (builtins.elemAt parts 0)}, ${norm (builtins.elemAt parts 1)}, ${norm (builtins.elemAt parts 2)})";

  surfaceVec3s = lib.unique (map (role: toGlslVec3 m3.${role}.rgb) surfaceRoles);
  distChecks = lib.concatStringsSep "\n" (
    map (v: "  minDist = min(minDist, length(rgb - ${v}));") surfaceVec3s
  );

  neutralMaskGlsl =
    if polarity == "dark" then
      ''
        float cMax = max(rgb.r, max(rgb.g, rgb.b));
        float cMin = min(rgb.r, min(rgb.g, rgb.b));
        float luma = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
        float neutralMask =
          (1.0 - smoothstep(${toString shaderCfg.neutralMaxLuma}, ${
            toString (shaderCfg.neutralMaxLuma + shaderCfg.smoothness)
          }, luma)) *
          (1.0 - smoothstep(${toString shaderCfg.neutralMaxSat}, ${
            toString (shaderCfg.neutralMaxSat + shaderCfg.smoothness)
          }, cMax - cMin));
        float mask = max(themeMask, neutralMask);
      ''
    else
      ''
        float mask = themeMask;
      '';

  shaderSource = ''
    void windowShader(inout vec4 color) {
      if (color.a <= 0.001) {
        return;
      }

      // Hyprland passes premultiplied alpha into windowShader.
      vec3 rgb = clamp(color.rgb / color.a, 0.0, 1.0);

      float minDist = 10.0;
    ${distChecks}

      float themeMask = 1.0 - smoothstep(${toString shaderCfg.similarity}, ${
        toString (shaderCfg.similarity + shaderCfg.smoothness)
      }, minDist);
      ${neutralMaskGlsl}
      float fade = clamp(x_FadeIn - x_FadeOut, 0.0, 1.0);
      float scale = mix(1.0, ${toString transparency.opacity}, mask * fade);
      color *= scale;
    }
  '';
in
lib.mkIf enabled {
  xdg.configFile."hypr/nix/shaders.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/shaders.nix); do not edit.
    if hl.plugin.darkwindow then
      hl.config({
        plugin = {
          darkwindow = {
            load_shaders = "",
          },
        },
      })

      hl.plugin.darkwindow.load_shader("andromeda_glass", {
        source = [=[
    ${shaderSource}
        ]=],
        introduces_transparency = true,
        fade_in_speed = 3,
        fade_out_speed = 3,
      })
    end
  '';
}
