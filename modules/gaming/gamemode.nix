# Used by games (Steam, Heroic).
{ config, lib, ... }:
let
  amdGpuDevice = config.andromeda.gaming.amdGpuDevice;
in
lib.mkIf config.andromeda.profiles.gaming.enable {
  users.users.${config.andromeda.user.name}.extraGroups = [ "gamemode" ];

  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
        inhibit_screensaver = 1;
      };
      gpu = lib.mkIf (amdGpuDevice != null) {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = amdGpuDevice;
        amd_performance_level = "high";
      };
    };
  };
}
