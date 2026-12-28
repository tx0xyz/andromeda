# Limo native Linux mod manager (NexusMods API, FOMOD, hardlink/symlink deployers).
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  home.packages = [ pkgs.limo ];
}
