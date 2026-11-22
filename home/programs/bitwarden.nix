# Bitwarden desktop; enable "SSH agent" in its settings to create the socket.
{ pkgs, ... }:
{
  home.packages = [ pkgs.bitwarden-desktop ];

  # Use Bitwarden's agent instead of the GNOME one (disabled in modules/).
  home.sessionVariables.SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
}
