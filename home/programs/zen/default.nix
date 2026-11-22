# Zen Browser profile is kept in the vault (the only config not managed by Nix).
{ config, ... }:
{
  xdg.configFile."zen".source = config.lib.file.mkOutOfStoreSymlink "/vault/AppData/ZenBrowser";
}
