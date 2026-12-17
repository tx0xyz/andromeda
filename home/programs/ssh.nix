# SSH client. Uses /vault/ssh when vault is enabled, otherwise ~/.ssh.
# Private/infra hosts live out-of-store in ${sshDir}/hosts.conf.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  sshDir = if vault.enable then "${vault.path}/ssh" else "${config.home.homeDirectory}/.ssh";
  host =
    {
      key,
      hostName ? null,
      user ? osConfig.andromeda.user.name,
      port ? 22,
    }:
    {
      IdentityFile = "${sshDir}/keys_/${key}.pub";
      IdentitiesOnly = true;
      Port = port;
      User = user;
    }
    // lib.optionalAttrs (hostName != null) {
      HostName = hostName;
    };
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "${sshDir}/hosts.conf" ];

    settings = {
      "*".UserKnownHostsFile = "${sshDir}/known_hosts";

      # Public Git hosting
      "github.com" = host {
        key = "github";
        user = "git";
      };
      "gitverse.ru" = host {
        key = "gitverse";
        user = "git";
        port = 2222;
      };
    };
  };
}
