# Bluetooth stack.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.bluetooth.enable {
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
}
