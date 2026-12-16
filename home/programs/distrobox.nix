# Distrobox backed by rootless Podman.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  debianHome =
    if vault.enable then
      "${vault.path}/AppData/Distrobox/debian"
    else
      "${config.home.homeDirectory}/.local/share/distrobox/debian";
in
lib.mkIf osConfig.andromeda.profiles.podman.enable {
  programs.distrobox = {
    enable = true;
    enableSystemdUnit = true;
    settings = {
      container_manager = "podman";
    };
    containers = {
      debian = {
        image = "docker.io/library/debian:13";
        home = debianHome;
        pull = true;
        entry = false;
        additional_packages = "git curl wget ca-certificates";
      }
      // lib.optionalAttrs vault.enable {
        volume = "${vault.path}:${vault.path}";
      };
    };
  };
}
