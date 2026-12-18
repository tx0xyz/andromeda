# Boot: UEFI loader (Lanzaboote Secure Boot or systemd-boot), kernel, tmpfs.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.andromeda.boot;
  generationLimit = if cfg.secureBoot.enable then config.boot.lanzaboote.configurationLimit else 5;
in
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.secureBoot.enable || cfg.loader == "systemd-boot";
          message = "andromeda.boot.secureBoot (Lanzaboote) requires andromeda.boot.loader = \"systemd-boot\".";
        }
      ];

      # Prune old system generations daily.
      systemd.services.nixos-prune-generations = {
        description = "Keep the five most recent NixOS system generations";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${config.nix.package}/bin/nix-env --profile /nix/var/nix/profiles/system --delete-generations +${toString generationLimit}";
        };
      };
      systemd.timers.nixos-prune-generations = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
        };
      };

      boot.loader.efi.efiSysMountPoint = cfg.efiSysMountPoint;
      boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;
      boot.loader.timeout = lib.mkDefault 1;

      boot.consoleLogLevel = 3;
      boot.kernelParams = [
        "quiet"
        "loglevel=3"
      ];

      environment.systemPackages = [ pkgs.efibootmgr ];
    }

    (lib.mkIf cfg.zenKernel.enable {
      boot.kernelPackages = pkgs.linuxPackages_zen;
    })

    (lib.mkIf cfg.secureBoot.enable {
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
      environment.systemPackages = [ pkgs.sbctl ];
    })

    (lib.mkIf (!cfg.secureBoot.enable && cfg.loader == "systemd-boot") {
      boot.loader.systemd-boot = {
        enable = lib.mkDefault true;
        configurationLimit = lib.mkDefault 5;
      };
    })

    (lib.mkIf (!cfg.secureBoot.enable && cfg.loader == "grub") {
      boot.loader.systemd-boot.enable = false;
      boot.loader.grub = {
        enable = true;
        efiSupport = lib.mkDefault true;
        efiInstallAsRemovable = lib.mkDefault true;
        device = lib.mkDefault "nodev";
        configurationLimit = 5;
      };
    })

    (lib.mkIf cfg.tmpfs.enable {
      boot.tmp = {
        useTmpfs = true;
        tmpfsSize = "50%";
      };
    })
  ];
}
