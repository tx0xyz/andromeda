{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.desktop.enable {
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
  };
}
