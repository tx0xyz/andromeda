# Libvirtd (QEMU/KVM), SPICE USB redirection, and virt-manager.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  enable =
    config.andromeda.profiles.libvirt.enable
    || (config.andromeda.profiles.accelVirt.enable && pkgs.stdenv.hostPlatform.isx86_64);
in
lib.mkIf enable {
  users.users.${config.andromeda.user.name}.extraGroups = [
    "libvirtd"
    "kvm"
  ];

  programs.virt-manager.enable = config.andromeda.profiles.desktop.enable;

  virtualisation = {
    spiceUSBRedirection.enable = config.andromeda.profiles.desktop.enable;

    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true;
        vhostUserPackages = [ pkgs.virtiofsd ];
      };
    };
  };

  # Allow DHCP/DNS and guest-to-host traffic on libvirt's default NAT bridge.
  networking.firewall.trustedInterfaces = [ "virbr0" ];
}
