# Spotify desktop client (it was a Flatpak on Arch). Port 57621 is used for
# local-network track sync; mDNS for Spotify Connect is covered by Avahi.
{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.spotify ];
  networking.firewall.allowedTCPPorts = [ 57621 ];
}
