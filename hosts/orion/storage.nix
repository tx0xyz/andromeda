# Storage: LUKS2 + LVM + btrfs on the system drive, swap with hibernation,
# plus the data drive (alphacrypt: /games, /external).
#
# btrfs layout on sysvg-root (top level, subvolid 5):
#   @arch/...                         -> Arch (not touched)
#   @nixos/@root @nixos/@home @nixos/@config -> this system
#   @vault, @shared                   -> shared by both systems (@shared holds the
#                                         sbctl PKI and the alphacrypt keyfile;
#                                         @sbkeys, @cryptdata are unmounted backups)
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
  bind = path: {
    device = path;
    fsType = "none";
    # Make the ordering after /var/lib/shared explicit.
    options = [
      "bind"
      "x-systemd.requires-mounts-for=/var/lib/shared"
    ];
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

    # System-level data shared with Arch (Bluetooth pairing keys, key material),
    # kept out of /vault. Arch mounts the same subvolume at /var/lib/shared.
    "/var/lib/shared" = sub "@shared";

    # Holds the keyfile for alphacrypt; must be mounted before it is opened.
    # (The old @cryptdata subvolume is kept unmounted as a backup.)
    "/etc/cryptsetup-keys.d" = bind "/var/lib/shared/cryptsetup-keys.d";

    # Shared sbctl PKI (PK/KEK/db) — used by lanzaboote (boot.nix). The old
    # @sbkeys subvolume is kept unmounted as a backup.
    "/var/lib/sbctl" = bind "/var/lib/shared/sbctl";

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
}
