# Local login (TTY and greetd/dux-greeter, which stacks `login`), doas, and
# polkit-1 require the password AND the registered security key, without a touch
# (the DMS lock screen uses `dankshell-u2f` in modules/desktop/dms.nix).
#
# Register the key once into the root-owned mapping file (outside Nix):
#   pamu2fcfg -P -u nyxiz | doas tee -a /etc/u2f_keys >/dev/null
#   doas chmod 0644 /etc/u2f_keys
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.u2f.enable {
  # `security.pam.u2f.enable` would turn u2fAuth on for every PAM service,
  # so only the settings are set here and specific services opt in explicitly.
  security.pam.u2f = {
    control = "required";
    settings = {
      authfile = "/etc/u2f_keys";
      # Same as Arch's dankshell-u2f: no touch required, key must be inserted.
      userpresence = 0;
      # Users without a registered key can still log in with the password
      # alone; remove once the key is registered to make it mandatory.
      nouserok = true;
    };
  };

  security.pam.services = {
    login.u2fAuth = true;
    doas.u2fAuth = true;
    polkit-1.u2fAuth = true;
  };

  # pamu2fcfg, used to register the key.
  environment.systemPackages = [ pkgs.pam_u2f ];
}
