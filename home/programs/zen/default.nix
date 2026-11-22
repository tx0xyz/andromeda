# Zen Browser (github:0xc000022070/zen-browser-flake). The profile is kept in
# the vault and is the only config not managed by Nix.
{ config, inputs, ... }:
{
  imports = [ inputs.zen-browser.homeModules.default ];

  programs.zen-browser.enable = true;

  xdg.configFile."zen".source = config.lib.file.mkOutOfStoreSymlink "/vault/AppData/ZenBrowser";
}
