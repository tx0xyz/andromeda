# Desktop applications without their own configuration.
{
  inputs,
  pkgs,
  ...
}: {
  home.packages = [
    pkgs.kdePackages.dolphin
    pkgs.telegram-desktop
    (pkgs.vesktop.override {withSystemVencord = true;})
    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.libreoffice
    pkgs.kdePackages.ark
    pkgs.qbittorrent
  ];
}
