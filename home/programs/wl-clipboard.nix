{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ pkgs.wl-clipboard ];
}
