# Boot: Secure Boot via lanzaboote (own keys), Zen kernel, systemd initrd.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  boot.kernelPackages = pkgs.linuxPackages_zen;

  # Lanzaboote replaces the systemd-boot module.
  # Source: lanzaboote docs/getting-started/prepare-your-system.md
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.lanzaboote = {
    enable = true;
    configurationLimit = 5;
    # Shared sbctl PKI (@shared, bound to /var/lib/sbctl via fileSystems in
    # storage.nix) — same keys as Arch, nothing copied into the repo or store.
    pkiBundle = "/var/lib/sbctl";
  };

  # Prune only the system profile; Lanzaboote handles the ESP on bootloader updates.
  systemd.services.nixos-prune-generations = {
    description = "Keep the five most recent NixOS system generations";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.nix.package}/bin/nix-env --profile /nix/var/nix/profiles/system --delete-generations +${toString config.boot.lanzaboote.configurationLimit}";
    };
  };
  systemd.timers.nixos-prune-generations = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };

  # ESP is mounted at /boot, shared with Arch (different subdirectories).
  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.loader.efi.canTouchEfiVariables = true;

  # systemd initrd (required for FIDO2 LUKS unlock, see storage.nix) is the
  # only initrd nixpkgs ships now — no option needed to enable it.

  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "loglevel=3"
  ];

  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "50%";
  };

  environment.systemPackages = [
    pkgs.sbctl
    pkgs.efibootmgr
  ];
}
