# Docker CLI plugins (compose and buildx) next to the docker CLI from the system
# module. ~/.docker/config.json holds registry credentials, so it is not
# managed by Nix.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.docker.enable {
  home.packages = [ pkgs.docker-compose ];

  home.file.".docker/cli-plugins/docker-compose".source = "${pkgs.docker-compose}/bin/docker-compose";
  home.file.".docker/cli-plugins/docker-buildx".source = "${pkgs.docker-buildx}/bin/docker-buildx";
}
