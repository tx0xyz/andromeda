# Steam. The library lives on the games disk (/games/SteamLibrary, shared with
# Arch): add it in Steam -> Settings -> Storage after the first start.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.gaming.enable {
  andromeda.unfreePackages = [
    "steam"
    "steam-with-millennium"
    "steam-unwrapped"
    "steam-original"
    "steam-run"
  ];

  programs.steam = {
    enable = true;
    package = pkgs.steamWithMillennium;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    # Remote Play and the local game transfer ports.
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
