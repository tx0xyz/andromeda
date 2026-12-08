# Networking: NetworkManager only. VPN plugins (l2tp, ipsec) are intentionally
# not carried over from Arch. Connection profiles contain secrets and are
# created by hand; nothing is declared here.
{ lib, ... }:
{
  networking.networkmanager.enable = lib.mkDefault true;

  # Do not block multi-user.target / graphical.target waiting for an active uplink.
  systemd.services.NetworkManager-wait-online.enable = false;

  # Default-deny inbound firewall; services open their own ports explicitly.
  networking.firewall.enable = true;
}
