# Desktop applications without their own configuration.
{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = with pkgs; [
    (vesktop.override { withSystemVencord = true; })
    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    telegram-desktop
    libreoffice
    kdePackages.ark
    qbittorrent
    ytmdesktop
  ];
}
