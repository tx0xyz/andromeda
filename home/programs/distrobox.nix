# Distrobox backed by rootless Podman.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.podman.enable {
  programs.distrobox = {
    enable = true;
    settings = {
      container_manager = "podman";
    };
  };
}
