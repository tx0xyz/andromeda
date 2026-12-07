# Logitech devices: udev rules, tray service, and system-level declarative
# device configuration via `solaar config` (no user session or config.yaml seed
# required).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  devices = config.andromeda.solaar.devices;
  solaarBin = lib.getExe config.programs.solaar.package;
  timeoutBin = lib.getExe' pkgs.coreutils "timeout";

  applyCommands = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      device: settings:
      let
        keyCommands = lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            key: value:
            "  ${timeoutBin} 10s ${solaarBin} config ${lib.escapeShellArg device} ${lib.escapeShellArg key} ${lib.escapeShellArg value} || true"
          ) settings
        );
      in
      ''
        if printf '%s\n' "$online" | ${lib.getExe pkgs.gnugrep} -qiF ${lib.escapeShellArg device}; then
        ${keyCommands}
        fi
      ''
    ) devices
  );
in
lib.mkIf config.andromeda.profiles.solaar.enable {
  programs.solaar = {
    enable = true;
    userService = {
      enable = true;
      window = "hide";
    };
  };

  systemd.services.solaar-config = lib.mkIf (devices != { }) {
    description = "Apply declarative Logitech device settings via solaar config";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    serviceConfig = {
      # Use Type=simple so a slow or hung `solaar` call never blocks
      # multi-user.target (and downstream services like power-profiles-daemon).
      Type = "simple";
      RuntimeMaxSec = "90s";
      ExecStart = pkgs.writeShellScript "solaar-apply-config" ''
        set -u
        online="$(${timeoutBin} 10s ${solaarBin} show 2>/dev/null || true)"
        ${applyCommands}
      '';
    };
  };

  services.udev.extraRules = lib.mkIf (devices != { }) ''
    ACTION=="add", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", TAG+="systemd", ENV{SYSTEMD_WANTS}+="solaar-config.service"
  '';
}
