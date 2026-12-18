# Desktop applications without their own configuration.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = with pkgs; [
    telegram-desktop
    libreoffice
    kdePackages.ark
    loupe
    intellij-idea
    rider
  ];
}
