{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  home.packages = [ pkgs.pineconemc ];

  # Share the existing ElyPrismLauncher data with Arch (PineconeMC uses the same directory).
  home.file.".local/share/ElyPrismLauncher".source =
    config.lib.file.mkOutOfStoreSymlink "/games/minecraft/ElyPrismLauncher";
}
