# Boot splash, same as on Arch: the firmware (BGRT) logo with a spinner. It
# also draws the LUKS/FIDO2 prompt of the systemd initrd.
{
  boot.plymouth = {
    enable = true;
    theme = "bgrt";
  };
}
