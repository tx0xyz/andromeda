# mDNS/DNS-SD: local name resolution (*.local) and service discovery, which
# WiVRn uses to announce itself to the headset.
{ config, lib, ... }:
lib.mkIf (config.andromeda.profiles.desktop.enable || config.andromeda.profiles.vr.enable) {
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    settings.publish = {
      disable-publishing = lib.mkDefault false;
      disable-user-service-publishing = lib.mkDefault false;
      publish-addresses = lib.mkDefault true;
    };
  };
}
