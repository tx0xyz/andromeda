# LSW (accel-virt GPU Windows VM stack on libvirtd, x86_64 only).
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (config.andromeda.profiles.lsw.enable && pkgs.stdenv.hostPlatform.isx86_64) {
  environment.systemPackages = [
    (pkgs.callPackage ../packages/lsw-gpu.nix { })
  ];

  virtualisation.libvirtd.qemu.verbatimConfig = ''
    namespaces = []
    cgroup_device_acl = [
      "/dev/null", "/dev/full", "/dev/zero",
      "/dev/random", "/dev/urandom",
      "/dev/ptmx", "/dev/kvm",
      "/dev/dri/renderD128", "/dev/dri/renderD129"
    ]
  '';
}
