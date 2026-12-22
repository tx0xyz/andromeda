# Filesystems for apollo (MacBook Pro 14" M1 Pro, Aurora installer layout).
# Kept explicit by UUID instead of importing aurora.nixosModules.image.
{ config, lib, ... }:
{
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/d88beba4-826d-5e1e-bba8-b632ccfa92c4";
    fsType = "btrfs";
    options = [
      "subvol=root"
      "compress=zstd:1"
    ];
  };

  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/d88beba4-826d-5e1e-bba8-b632ccfa92c4";
    fsType = "btrfs";
    options = [
      "subvol=home"
      "compress=zstd:1"
    ];
  };

  fileSystems."/vault" = {
    device = "/dev/disk/by-uuid/d88beba4-826d-5e1e-bba8-b632ccfa92c4";
    fsType = "btrfs";
    options = [
      "subvol=@vault"
      "compress=zstd:1"
    ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/2025cecd-807c-5835-9ad4-e547cfdeb279";
    fsType = "ext4";
  };

  fileSystems."/boot/efi" = {
    device = "/dev/disk/by-uuid/64AA-96A5";
    fsType = "vfat";
  };

  # Disable CoW (+C) on libvirt VM images directory on Btrfs root to avoid fragmentation.
  systemd.tmpfiles.rules = lib.mkIf config.andromeda.profiles.libvirt.enable [
    "d /var/lib/libvirt 0755 root root -"
    "d /var/lib/libvirt/images 0711 root root -"
    "h /var/lib/libvirt/images - - - - +C"
  ];
}
