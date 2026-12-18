# Touch ID / fingerprint PAM authentication for doas and the DMS lock screen.
# Leave login.fprintAuth untouched so post-reboot logins remain password-only
# (per Aurora's sep.nix).
# When Aurora's aurora-touchid-rearm is available, wire it after pam_unix in
# doas and dankshell (matching Aurora's sep.nix) so a successful password entry
# re-arms Touch ID after lockout.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  rearmServices = [
    "doas"
    "dankshell"
  ];
in
lib.mkIf config.services.fprintd.enable {
  security.pam.services = lib.mkMerge [
    {
      doas.fprintAuth = true;
      dankshell.fprintAuth = true;
    }
    (lib.mkIf (pkgs ? aurora-touchid-rearm) (
      lib.genAttrs rearmServices (
        name:
        let
          unix = config.security.pam.services.${name}.rules.auth.unix;
        in
        {
          rules.auth = {
            unix.control = lib.mkForce "[success=ok new_authtok_reqd=ok default=2]";
            aurora-touchid-rearm = {
              inherit (unix) enable;
              order = unix.order + 1;
              control = "optional";
              modulePath = "${pkgs.aurora-touchid-rearm}/lib/security/pam_aurora_touchid.so";
            };
            aurora-touchid-rearm-done = {
              inherit (unix) enable;
              order = unix.order + 2;
              control = "sufficient";
              modulePath = "${pkgs.pam}/lib/security/pam_permit.so";
            };
          };
        }
      )
    ))
  ];
}
