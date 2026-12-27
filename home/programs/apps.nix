# Desktop applications without their own configuration.
{
  lib,
  osConfig,
  pkgs,
  inputs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = with pkgs; [
    telegram-desktop
    libreoffice
    kdePackages.ark
    loupe
    inputs.aeri.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
