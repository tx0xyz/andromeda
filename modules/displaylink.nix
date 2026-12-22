# DisplayLink USB graphics support (EVDI kernel module + DisplayLinkManager).
# Wayland-native setup avoiding Xorg configuration and nixpkgs' unguarded
# suspend FIFO hooks (NixOS/nixpkgs#151706).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.andromeda.displaylink;
  expectedVersion = "6.3.0-48";

  displaylinkSrc = pkgs.fetchurl {
    name = "displaylink-630.zip";
    url = "https://www.synaptics.com/sites/default/files/exe_files/2026-06/DisplayLink%20USB%20Graphics%20Software%20for%20Ubuntu6.3-EXE.zip";
    hash = "sha256-cmmFbHUnBgxRMhXOG1o2/vB02Oicq4m8qxPfNCrM4Jg=";
  };

  evdi = config.boot.kernelPackages.evdi;
  displaylink =
    (pkgs.displaylink.override {
      linuxPackages = config.boot.kernelPackages;
    }).overrideAttrs
      (_old: {
        src = displaylinkSrc;
      });
in
lib.mkIf config.andromeda.profiles.displaylink.enable {
  assertions = [
    {
      assertion = pkgs.displaylink.version == expectedVersion;
      message = "modules/displaylink.nix pins fetchurl for DisplayLink ${expectedVersion}, but nixpkgs provides ${pkgs.displaylink.version}. Update expectedVersion and displaylinkSrc in modules/displaylink.nix.";
    }
  ];

  andromeda.unfreePackages = [ "displaylink" ];

  boot.extraModulePackages = [ evdi ];
  boot.kernelModules = [ "evdi" ];
  boot.extraModprobeConfig = lib.mkIf (cfg.initialDeviceCount > 0) ''
    options evdi initial_device_count=${toString cfg.initialDeviceCount}
  '';

  # Installs 99-displaylink.rules to start dlm.service on demand when a
  # DisplayLink USB device (vendor 17e9) is attached.
  services.udev.packages = [ displaylink ];

  systemd.services.dlm = {
    description = "DisplayLink Manager Service";
    after = [ "display-manager.service" ];
    serviceConfig = {
      ExecStart = "${displaylink}/bin/DisplayLinkManager";
      Restart = "on-failure";
      RestartSec = 5;
      LogsDirectory = "displaylink";
    };
  };

  # Guarded suspend/resume notifications so sleep never hangs or creates
  # stray regular files in /tmp when dlm.service is stopped.
  powerManagement.powerDownCommands = ''
    if ${config.systemd.package}/bin/systemctl is-active --quiet dlm.service && [ -p /tmp/PmMessagesPort_in ]; then
      if [ -p /tmp/PmMessagesPort_out ]; then
        ${pkgs.coreutils}/bin/timeout 2 ${pkgs.bash}/bin/bash -c \
          'while read -r -n 1 -t 1; do : ; done < /tmp/PmMessagesPort_out' || true
      fi
      ${pkgs.coreutils}/bin/timeout 2 ${pkgs.bash}/bin/bash -c \
        'echo "S" > /tmp/PmMessagesPort_in' || true
      if [ -p /tmp/PmMessagesPort_out ]; then
        ${pkgs.coreutils}/bin/timeout 10 ${pkgs.bash}/bin/bash -c \
          'read -r -n 1 -t 10 < /tmp/PmMessagesPort_out' || true
      fi
    fi
  '';

  powerManagement.resumeCommands = ''
    if ${config.systemd.package}/bin/systemctl is-active --quiet dlm.service && [ -p /tmp/PmMessagesPort_in ]; then
      ${pkgs.coreutils}/bin/timeout 2 ${pkgs.bash}/bin/bash -c \
        'echo "R" > /tmp/PmMessagesPort_in' || true
    fi
  '';
}
