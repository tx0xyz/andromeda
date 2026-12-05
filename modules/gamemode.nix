# Used by games (Steam, Heroic).
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.gaming.enable {
  programs.gamemode.enable = true;
}
