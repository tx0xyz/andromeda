# Shared configuration across all Andromeda hosts.
{
  networking.domain = "lan";

  andromeda = {
    user = {
      name = "nyxiz";
      uid = 1000;
      authorizedKeys = [
        # priv-infra
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFRkzEj6ookNFrjGAh0ExzaLZ8P5V3PKkqJNnyfmjhVn tx0@apollo"
      ];
      vault.enable = true;
    };

    solaar.devices = {
      "MX Master 3S" = {
        dpi = "1000";
        hires-scroll-mode = "false";
        hires-smooth-invert = "false";
        hires-smooth-resolution = "false";
        scroll-ratchet = "Ratcheted";
        smart-shift = "50";
        thumb-scroll-invert = "false";
        thumb-scroll-mode = "false";
      };
      "M720 Triathlon" = {
        pointer_speed = "256";
        hires-scroll-mode = "false";
        hires-smooth-invert = "false";
        hires-smooth-resolution = "false";
      };
    };
  };
}
