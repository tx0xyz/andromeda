{ config, pkgs, ... }:

{
  home.packages = [ pkgs.pineconemc ];

  # Share the existing ElyPrismLauncher data with Arch (PineconeMC uses the same directory).
  home.file.".local/share/ElyPrismLauncher".source =
    config.lib.file.mkOutOfStoreSymlink "/games/minecraft/ElyPrismLauncher";
}
