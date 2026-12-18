# OpenSSH server with key-only authentication.
{
  config,
  lib,
  options,
  ...
}:
{
  config = lib.mkMerge [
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

    (lib.optionalAttrs (options ? aurora && options.aurora ? openssh) {
      # Aurora clears sshd.wantedBy via mkForce [] unless startAtBoot is true.
      aurora.openssh.startAtBoot = true;
    })
  ];
}
