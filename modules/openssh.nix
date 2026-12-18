# OpenSSH server with key-only authentication.
{ config, ... }:
{
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.${config.andromeda.user.name}.openssh.authorizedKeys.keys =
    config.andromeda.user.authorizedKeys;
}
