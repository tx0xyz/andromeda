# Host orion: host-specific hardware/storage + shared policy modules.
_: {
  imports = [
    # Host-specific (unique to this physical machine).
    ./hardware-configuration.nix
    ./hardware.nix
    ./storage.nix

    # Shared across hosts.
    ../../modules/boot.nix
    ../../modules/network.nix
    ../../modules/users.nix
    ../../modules/home.nix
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
