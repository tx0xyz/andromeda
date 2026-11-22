# Storage: LUKS2 + LVM + btrfs on the system drive (nvme1n1), swap with
# hibernation. The second drive (alphacrypt/alphavg, @games/@external) is
# out of scope for this increment — see CONTEXT.md.
#
# btrfs layout on sysvg-root (top level, subvolid 5):
#   @arch/...                         -> Arch (not touched)
#   @nixos/@root @nixos/@home @nixos/@config -> this system
#   @vault, @cryptdata, @sbkeys       -> shared by both systems
_:
let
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

    # Holds the keyfile for alphacrypt (future increment); must be mounted
    # before it is opened.
    "/etc/cryptsetup-keys.d" = sub "@cryptdata";

    # Shared sbctl PKI (PK/KEK/db) — used by lanzaboote (boot.nix).
    "/var/lib/sbctl" = sub "@sbkeys";

    "/boot" = {
      device = "/dev/disk/by-partlabel/esp";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  # --- Swap and hibernation. The swap LV lives inside syscrypt, so it is
  # available in the initrd after the FIDO2 unlock; `resume=` is added to the
  # kernel command line and therefore to the lanzaboote UKI.
  swapDevices = [ { device = "/dev/mapper/sysvg-swap"; } ];
  boot.resumeDevice = "/dev/mapper/sysvg-swap";
}
