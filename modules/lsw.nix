{ inputs, pkgs, ... }:

{
  environment.systemPackages = [
    inputs.lsw.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };
}
