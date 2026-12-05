# Boot splash: the firmware (BGRT) logo with a spinner. It also draws the
# LUKS/FIDO2 prompt of the systemd initrd.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.boot.plymouth.enable {
  boot.plymouth = {
    enable = true;
    theme = "bgrt";
    font = "${pkgs.terminus_font_ttf}/share/fonts/truetype/TerminusTTF.ttf";
  };
}
