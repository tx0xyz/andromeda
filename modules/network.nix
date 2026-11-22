# Networking: NetworkManager only. VPN plugins (l2tp, ipsec) are intentionally
# not carried over from Arch. Connection profiles contain secrets and are
# created by hand (see docs/secrets.md); nothing is declared here.
_: {
  networking.networkmanager.enable = true;

  # Default-deny inbound firewall; services open their own ports explicitly.
  networking.firewall.enable = true;
}
