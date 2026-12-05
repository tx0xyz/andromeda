# GNOME Keyring, unlocked at login with the user's password through PAM
# (greetd and TTY both stack the `login` service). Declared explicitly so it
# does not depend on any desktop module.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.desktop.enable {
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
}
