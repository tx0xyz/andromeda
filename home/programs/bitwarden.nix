# Bitwarden desktop; enable "SSH agent" in its settings to create the socket.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  sshAuthSock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ pkgs.bitwarden-desktop ];

  # Use Bitwarden's agent instead of the GNOME one (disabled in modules/).
  # environment.d does not expand systemd %h specifiers, so use the resolved path.
  # In shell sessions, preserve any existing SSH_AUTH_SOCK (e.g. forwarded over SSH).
  systemd.user.sessionVariables.SSH_AUTH_SOCK = sshAuthSock;
  home.sessionVariables.SSH_AUTH_SOCK = "\${SSH_AUTH_SOCK:-${sshAuthSock}}";
}
