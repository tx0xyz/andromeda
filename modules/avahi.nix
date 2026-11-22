# mDNS/DNS-SD: local name resolution (*.local) and service discovery, which
# WiVRn uses to announce itself to the headset.
{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    publish = {
      enable = true;
      userServices = true;
    };
  };
}
