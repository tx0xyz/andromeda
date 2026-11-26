# Desktop applications without their own configuration.
{
  inputs,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    (vesktop.override {withSystemVencord = true;})
    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    kdePackages.dolphin
    telegram-desktop
    libreoffice
    kdePackages.ark
    qbittorrent
    ytmdesktop
  ];
}
