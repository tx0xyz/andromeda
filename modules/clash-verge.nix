# Clash Verge Rev (mihomo) proxy client with privileged TUN service mode.
{
  config,
  lib,
  ...
}:
lib.mkIf config.andromeda.profiles.clashVerge.enable {
  programs.clash-verge = {
    enable = true;
    serviceMode = true;
    tunMode = true;
    autoStart = config.andromeda.clashVerge.autoStart;
    group = "wheel";
  };
}
