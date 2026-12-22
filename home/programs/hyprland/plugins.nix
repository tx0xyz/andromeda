# Hyprland plugins built against nixpkgs Hyprland (replaces hyprpm).
{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hyprcapture = pkgs.callPackage "${inputs.hyprcapture}/nix/package.nix" {
    src = inputs.hyprcapture;
  };
  transparency = osConfig.andromeda.theme.transparency;
  useDarkwindow = transparency.enable && transparency.shader.enable;
  darkwindow = pkgs.hyprlandPlugins.hypr-darkwindow;
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ hyprcapture ] ++ lib.optional useDarkwindow darkwindow;

  xdg.configFile."hypr/nix/plugins.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/plugins.nix); do not edit.
    hl.plugin.load("${hyprcapture}/lib/libhyprcapture.so")
  ''
  + lib.optionalString useDarkwindow ''
    hl.plugin.load("${darkwindow}/lib/libhypr-darkwindow.so")
  '';
}
