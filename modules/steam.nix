# Steam. The library lives on the games disk (/games/SteamLibrary, shared with
# Arch): add it in Steam -> Settings -> Storage after the first start.
{
  programs.steam = {
    enable = true;
    # Remote Play and the local game transfer ports.
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
