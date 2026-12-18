# Libvirtd, virt-manager, and LSW (accel-virt GPU Windows VM stack).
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

  users.users.${config.andromeda.user.name}.extraGroups = [
    "libvirtd"
    "kvm"
  ];

  programs.virt-manager.enable = true;

  virtualisation = {
    spiceUSBRedirection.enable = true;

    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true;
        vhostUserPackages = [ pkgs.virtiofsd ];
        # Allow custom emulators (e.g. lsw-qemu-system-x86_64) to access host
        # DRM render nodes for Vulkan/accel-virt GPU acceleration.
        verbatimConfig = ''
          namespaces = []
          cgroup_device_acl = [
            "/dev/null", "/dev/full", "/dev/zero",
            "/dev/random", "/dev/urandom",
            "/dev/ptmx", "/dev/kvm",
            "/dev/dri/renderD128", "/dev/dri/renderD129"
          ]
        '';
      };
    };
  };

  # Allow DHCP/DNS and guest-to-host traffic on libvirt's default NAT bridge.
  networking.firewall.trustedInterfaces = [ "virbr0" ];
}
