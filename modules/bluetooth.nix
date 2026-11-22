# Bluetooth with the pairing keys shared with Arch: /var/lib/bluetooth is a bind
# mount of /var/lib/shared/bluetooth (@shared, root-only), so a device paired in either system
# works in both. Arch mounts the same directory from its fstab.
{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  fileSystems."/var/lib/bluetooth" = {
    device = "/var/lib/shared/bluetooth";
    fsType = "none";
    options = [
      "bind"
      "nofail"
    ];
  };

  systemd.services.bluetooth.unitConfig.RequiresMountsFor = [
    "/var/lib/bluetooth"
    "/var/lib/shared"
  ];
}
