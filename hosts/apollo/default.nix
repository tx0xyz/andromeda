# Host apollo: Apple MacBook Pro 14" M1 Pro (NixOS Aurora), Andromeda profiles.
{
  inputs,
  umport,
  ...
}:
{
  imports = [
    ./dms.nix
    ./hardware.nix
    ./monitors.nix
    ./storage.nix

    ../../home
  ]
  ++ umport { path = ../../modules; };

  networking.hostName = "apollo";
  networking.domain = "lan";
  nixpkgs.hostPlatform = "aarch64-linux";

  andromeda = {
    user = {
      name = "nyxiz";
      uid = 1000;
      # Keep existing mutable password from Aurora firstboot (no /etc/secrets yet).
      hashedPasswordFile = null;
      authorizedKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFRkzEj6ookNFrjGAh0ExzaLZ8P5V3PKkqJNnyfmjhVn tx0@apollo"
      ];
      vault.enable = true;
    };

    boot = {
      loader = "grub";
      efiSysMountPoint = "/boot/efi";
      secureBoot.enable = false;
      zenKernel.enable = false;
      tmpfs.enable = true;
      plymouth = {
        enable = true;
        theme = "aurora";
      };
    };

    profiles = {
      desktop.enable = true;
      gaming.enable = false;
      vr.enable = false;
      ai.enable = true;
      podman.enable = true;
      lsw.enable = false;
      android.enable = false;
      bluetooth.enable = true;
      solaar.enable = true;
      u2f.enable = true;
      syncthing.enable = true;
      easyeffects.enable = false;
    };

    theme = {
      image = inputs.wallpapers + "/wallhaven-mlrmjk.jpg";
      polarity = "dark";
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

  system.stateVersion = "26.05";
}
