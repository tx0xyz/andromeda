# Desktop applications without their own configuration.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = with pkgs; [
    (vesktop.override { withSystemVencord = true; })
    telegram-desktop
    libreoffice
    kdePackages.ark
    ytmdesktop
  ];
}
