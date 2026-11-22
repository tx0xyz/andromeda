# Host orion: host-specific hardware/storage + shared policy modules.
{ lib, ... }:
{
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
    ../../modules/desktop.nix
  ];

  networking.hostName = "orion";
  networking.domain = "lan";
  nixpkgs.hostPlatform = "x86_64-linux";
  # claude-code's license is marked unfree; allow just this package rather
  # than opening up nixpkgs.config.allowUnfree globally.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "claude-code" ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = "26.11";
}
