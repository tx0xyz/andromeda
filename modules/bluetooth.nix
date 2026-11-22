# Bluetooth with the pairing keys shared with Arch: /var/lib/bluetooth is the
# nested subvolume @shared/bluetooth (mounted in hosts/orion/storage.nix), so a
# device paired in either system works in both.
{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  systemd.services.bluetooth.unitConfig.RequiresMountsFor = "/var/lib/bluetooth";
}
