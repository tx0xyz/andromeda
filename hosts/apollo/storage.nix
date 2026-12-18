# Filesystems for apollo (MacBook Pro 14" M1 Pro, Aurora installer layout).
# Kept explicit by UUID instead of importing aurora.nixosModules.image.
{ ... }:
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
}
