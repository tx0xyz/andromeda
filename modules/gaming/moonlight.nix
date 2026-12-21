# Moonlight Qt game streaming client (connects to Moonshine/Sunshine hosts).
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.moonlight.enable {
  programs.moonlight-qt = {
    enable = true;
    capSysNice = true;
  };
}
