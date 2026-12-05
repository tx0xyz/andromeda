# Bitwarden desktop; enable "SSH agent" in its settings to create the socket.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ pkgs.bitwarden-desktop ];

  # Use Bitwarden's agent instead of the GNOME one (disabled in modules/),
  # but preserve any existing SSH_AUTH_SOCK (e.g. forwarded over SSH).
  systemd.user.sessionVariables.SSH_AUTH_SOCK = "%h/.bitwarden-ssh-agent.sock";
  programs.fish.shellInit = ''
    if not set -q SSH_AUTH_SOCK
      set -gx SSH_AUTH_SOCK "$HOME/.bitwarden-ssh-agent.sock"
    end
  '';
}
