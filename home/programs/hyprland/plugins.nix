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
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ hyprcapture ];

  xdg.configFile."hypr/nix/plugins.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/plugins.nix); do not edit.
    hl.plugin.load("${hyprcapture}/lib/libhyprcapture.so")
  '';
}
