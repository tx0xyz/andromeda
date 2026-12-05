# GNOME Keyring, unlocked at login with the user's password through PAM
# (greetd and TTY both stack the `login` service). Bitwarden provides the SSH
# agent (see home/programs/bitwarden.nix), so gcr-ssh-agent is disabled.
{ config, lib, ... }:
{
  services.gnome.gcr-ssh-agent.enable = false;

  services.gnome.gnome-keyring.enable = lib.mkIf config.andromeda.profiles.desktop.enable true;
  security.pam.services.login.enableGnomeKeyring =
    lib.mkIf config.andromeda.profiles.desktop.enable true;
}
