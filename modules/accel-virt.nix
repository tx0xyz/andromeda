# Standalone accel-virt GPU stack wired into libvirtd with patched QEMU
# (SPICE + OpenGL, GTK + OpenGL, virtio-gpu-av-pci; x86_64 only).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  accelVirt = pkgs.callPackage ../packages/accel-virt.nix { };
in
lib.mkIf (config.andromeda.profiles.accelVirt.enable && pkgs.stdenv.hostPlatform.isx86_64) {
  environment.systemPackages = [ accelVirt ];

  # Expose stable /run/current-system/sw paths for VM XML configs.
  environment.pathsToLink = [
    "/lib/accel-virt"
    "/share/accel-virt"
  ];

  virtualisation.libvirtd.qemu = {
    package = accelVirt.qemu;
    # Libvirt's default seccomp sandbox sets spawn=deny, blocking virtio-gpu-av-pci
    # from spawning av-renderer (needed to isolate the executor's EGL context from
    # QEMU's SPICE+OpenGL context).
    verbatimConfig = ''
      namespaces = []
      seccomp_sandbox = 0
      cgroup_device_acl = [
        "/dev/null", "/dev/full", "/dev/zero",
        "/dev/random", "/dev/urandom",
        "/dev/ptmx", "/dev/kvm",
        "/dev/dri/renderD128", "/dev/dri/renderD129"
      ]
    '';
  };
}
