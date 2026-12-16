# Podman user-level tooling and DOCKER_HOST wiring to the rootless user socket.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  podmanSock = "unix:///run/user/${toString osConfig.andromeda.user.uid}/podman/podman.sock";
in
lib.mkIf osConfig.andromeda.profiles.podman.enable {
  home.packages = [ pkgs.podman-compose ];

  # Point Docker-compatible clients at the rootless podman user socket.
  home.sessionVariables.DOCKER_HOST = podmanSock;
  systemd.user.sessionVariables.DOCKER_HOST = podmanSock;
}
