# GNOME Keyring, unlocked at login with the user's password through PAM
# (greetd and TTY both stack the `login` service). Declared explicitly so it
# does not depend on the GNOME desktop module being enabled.
{
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
}
