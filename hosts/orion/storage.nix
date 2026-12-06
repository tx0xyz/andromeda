# Storage: LUKS2 + LVM + btrfs on the system drive, swap with hibernation,
# plus the data drive (alphacrypt: /games, /external).
#
# btrfs layout on sysvg-root (top level, subvolid 5):
#   @arch/...                         -> Arch (not touched)
#   @nixos/@root @nixos/@home @nixos/@config -> this system
#   @vault, @shared                   -> shared by both systems (@shared nests the
#                                         subvolumes sbctl, cryptsetup-keys.d, bluetooth,
#                                         libvirt-images; the former @sbkeys/@cryptdata
#                                         were removed)
_:
let
  dataOpts = [
    "discard=async"
    "space_cache=v2"
    "nofail" # a failed unlock must not block boot
    "x-systemd.device-timeout=10s"
  ];
  data = name: {
    device = "/dev/mapper/alphavg-alpha";
    fsType = "btrfs";
    options = [ "subvol=${name}" ] ++ dataOpts;
  };
  sysRoot = "/dev/mapper/sysvg-root";
  btrfsOpts = [
    "compress=zstd:3"
    "ssd"
    "discard=async"
    "space_cache=v2"
  ];
  sub = name: {
    device = sysRoot;
    fsType = "btrfs";
    options = [ "subvol=${name}" ] ++ btrfsOpts;
  };
in
{
  # --- LUKS: system drive, unlocked in the systemd initrd with the FIDO2 key
  # (recovery passphrase also enrolled as a separate keyslot).
  boot.initrd.luks.devices.syscrypt = {
    device = "/dev/disk/by-partlabel/syscrypt";
    allowDiscards = true;
    crypttabExtraOpts = [ "fido2-device=auto" ];
  };

  # LVM (sysvg) inside syscrypt must be activated in the initrd.
  services.lvm.enable = true;
  boot.initrd.services.lvm.enable = true;

  # --- Filesystems on the system drive.
  fileSystems = {
    "/" = sub "@nixos/@root";
    "/home" = sub "@nixos/@home";
    "/etc/nixos" = sub "@nixos/@config";
    "/vault" = sub "@vault";

    # System-level data shared with Arch lives in subvolumes nested in @shared,
    # kept out of /vault.

    # Holds the keyfile for alphacrypt; must be mounted before it is opened.
    "/etc/cryptsetup-keys.d" = sub "@shared/cryptsetup-keys.d";

    # Shared sbctl PKI (PK/KEK/db) — used by lanzaboote (boot.nix).
    "/var/lib/sbctl" = sub "@shared/sbctl";

    # Bluetooth pairing keys (BlueZ state); the system still boots without them.
    "/var/lib/bluetooth" = sub "@shared/bluetooth" // {
      options = [
        "subvol=@shared/bluetooth"
        "nofail"
      ]
      ++ btrfsOpts;
    };

    # Libvirt VM disk images (NOCOW set via chattr +C on the subvolume root);
    # the system still boots without them.
    "/var/lib/libvirt/images" = sub "@shared/libvirt-images" // {
      options = [
        "subvol=@shared/libvirt-images"
        "nofail"
      ]
      ++ btrfsOpts;
    };

    # --- Data drive (alphacrypt -> alphavg/alpha, btrfs, no compression).
    "/games" = data "@games";
    "/external" = data "@vault"; # NOT the main @vault (that one is /vault)

    "/boot" = {
      device = "/dev/disk/by-partlabel/esp";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  # alphacrypt is not needed to boot: it is opened in stage 2 by
  # systemd-cryptsetup-generator from /etc/crypttab, with the keyfile from the
  # /etc/cryptsetup-keys.d mount (the key itself stays outside the repo).
  environment.etc.crypttab.text = ''
    alphacrypt /dev/disk/by-partlabel/alphacrypt /etc/cryptsetup-keys.d/alphacrypt.key discard,nofail
  '';

  # --- Swap and hibernation. The swap LV lives inside syscrypt, so it is
  # available in the initrd after the FIDO2 unlock; `resume=` is added to the
  # kernel command line and therefore to the lanzaboote UKI.
  swapDevices = [ { device = "/dev/mapper/sysvg-swap"; } ];
  boot.resumeDevice = "/dev/mapper/sysvg-swap";

  # Ensure @shared/bluetooth is mounted before BlueZ starts.
  systemd.services.bluetooth.unitConfig.RequiresMountsFor = "/var/lib/bluetooth";

  # Ensure @shared/libvirt-images is mounted before libvirtd starts, and keep
  # the NOCOW (+C) attribute enforced on the mountpoint.
  systemd.services.libvirtd.unitConfig.RequiresMountsFor = "/var/lib/libvirt/images";
  systemd.tmpfiles.rules = [
    "h /var/lib/libvirt/images - - - - +C"
  ];
}
