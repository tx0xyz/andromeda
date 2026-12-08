# Docker daemon (rootful). Membership of the docker group is root-equivalent,
# which matches the passwordless doas setup anyway.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.docker.enable {
  virtualisation.docker = {
    enable = true;
    # Start dockerd on demand via docker.socket instead of blocking boot.
    enableOnBoot = false;
  };
  users.users.${config.andromeda.user.name}.extraGroups = [ "docker" ];
}
