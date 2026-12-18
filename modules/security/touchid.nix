# Touch ID / fingerprint PAM authentication for doas and the DMS lock screen.
# Leave login.fprintAuth untouched so post-reboot logins remain password-only
# (per Aurora's sep.nix).
{ config, lib, ... }:
lib.mkIf config.services.fprintd.enable {
  security.pam.services = {
    doas.fprintAuth = true;
    dankshell.fprintAuth = true;
  };
}
