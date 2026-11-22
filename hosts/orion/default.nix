# Host orion: composition of modules and host-specific identity.
_: {
  imports = [
    ../../hardware-configuration.nix
    ../../modules/hardware.nix
    ../../modules/boot.nix
    ../../modules/storage.nix
    ../../modules/network.nix
    ../../modules/users.nix
  ];

  networking.hostName = "orion";
  networking.domain = "lan";
  nixpkgs.hostPlatform = "x86_64-linux";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = "26.11";
}
