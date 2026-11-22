# Docker daemon (rootful, as on Arch). Membership of the docker group is
# root-equivalent, which matches the passwordless doas setup anyway.
{
  virtualisation.docker.enable = true;
  users.users.nyxiz.extraGroups = [ "docker" ];
}
