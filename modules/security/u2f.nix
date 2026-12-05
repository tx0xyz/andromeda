# Local login (TTY and greetd/dux-greeter, which stacks `login`) needs the
# password AND the registered security key, without a touch. doas is not affected.
#
# Register the key once (stored per user, outside Nix):
#   mkdir -p ~/.config/Yubico && pamu2fcfg -P > ~/.config/Yubico/u2f_keys
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.u2f.enable {
  # `security.pam.u2f.enable` would turn u2fAuth on for every PAM service,
  # so only the settings are set here and `login` opts in explicitly.
  security.pam.u2f = {
    control = "required";
    settings = {
      # Same as Arch's dankshell-u2f: no touch required, key must be inserted.
      userpresence = 0;
      # Users without a registered key can still log in with the password
      # alone; remove once the key is registered to make it mandatory.
      nouserok = true;
      timeout = 10;
    };
  };

  security.pam.services.login.u2fAuth = true;

  # pamu2fcfg, used to register the key.
  environment.systemPackages = [ pkgs.pam_u2f ];
}
