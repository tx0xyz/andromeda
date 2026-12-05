# Used by Lutris games (`gamemode: true` in their configs).
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.gaming.enable {
  programs.gamemode.enable = true;
}
