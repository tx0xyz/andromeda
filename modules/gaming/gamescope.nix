# Gamescope micro-compositor (usable standalone and from Steam launch options).
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.gaming.enable {
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };
}
