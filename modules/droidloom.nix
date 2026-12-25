# Droidloom: Android applications in native Wayland windows.
{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.andromeda;
in
{
  imports = [
    inputs.droidloom.nixosModules.default
  ];

  config = lib.mkIf cfg.profiles.droidloom.enable {
    programs.droidloom = {
      enable = true;
      gapps = cfg.droidloom.gapps;
    };
  };
}
