# Zen Browser (github:0xc000022070/zen-browser-flake). When the vault is
# enabled, the profile is symlinked into the shared vault.
{
  config,
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
in
{
  imports = [ inputs.zen-browser.homeModules.default ];

  config = lib.mkIf osConfig.andromeda.profiles.desktop.enable {
    programs.zen-browser = {
      enable = true;
      unwrappedPackage = (import inputs.zen-browser { inherit pkgs; }).beta-unwrapped;
    };

    xdg.configFile."zen" = lib.mkIf vault.enable {
      source = config.lib.file.mkOutOfStoreSymlink "${vault.path}/AppData/ZenBrowser";
    };
  };
}
