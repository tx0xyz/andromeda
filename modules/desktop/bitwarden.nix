# Bitwarden Desktop installed at the system level so polkitd picks up its
# bundled `share/polkit-1/actions/com.bitwarden.Bitwarden.policy` (required for
# "Unlock with system authentication" / Touch ID via polkit-1 + fprintd).
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.desktop.enable {
  security.polkit.enable = true;
  environment.systemPackages = [ pkgs.bitwarden-desktop ];
}
