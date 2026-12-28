# Hardware support for orion (MSI MS-7E79, Ryzen 7 7700, RX 9070,
# Realtek RTL8126, Qualcomm WCN785x Wi-Fi).
{ pkgs, ... }:
{
  # Firmware for amdgpu (Navi 48), ath12k Wi-Fi and Bluetooth.
  hardware.enableRedistributableFirmware = true;

  # Mesa userspace for the discrete GPU (RADV via Mesa; 32-bit for Steam/Wine).
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Load amdgpu early so the KMS console appears before the LUKS prompt.
  boot.initrd.kernelModules = [ "amdgpu" ];

  # Unlock the overdrive/power features used by LACT. Same value as the
  # Arch modprobe.d snippet.
  boot.extraModprobeConfig = ''
    options amdgpu ppfeaturemask=0xFFF7FFFF
  '';

  # GPU monitoring, power limit, undervolt, and fan curve control (GUI + lactd).
  # Keep `settings` unset so /etc/lact/config.yaml stays editable from the GUI.
  services.lact.enable = true;

  # Needed by tools such as OpenRGB and sensors.
  boot.kernelModules = [ "i2c-dev" ];
  hardware.i2c.enable = true;

  environment.systemPackages = [
    pkgs.amdgpu_top
    pkgs.lm_sensors
    pkgs.usbutils
    pkgs.pciutils
  ];
}
