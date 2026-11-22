# mDNS/DNS-SD: local name resolution (*.local) and service discovery, which
# WiVRn uses to announce itself to the headset.
{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    settings.publish = {
      disable-publishing = false;
      disable-user-service-publishing = false;
      publish-addresses = true;
    };
  };
}
