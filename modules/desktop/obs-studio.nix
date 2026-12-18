{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.desktop.enable {
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = lib.mkDefault true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-vaapi
      obs-pipewire-audio-capture
      obs-vkcapture
    ];
  };
}
