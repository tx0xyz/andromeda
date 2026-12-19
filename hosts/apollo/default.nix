# Host apollo: Apple MacBook Pro 14" M1 Pro (NixOS Aurora), Andromeda profiles.
{
  inputs,
  ...
}:
{
  imports = [
    ./dms.nix
    ./hardware.nix
    ./monitors.nix
    ./storage.nix
  ];

  networking.hostName = "apollo";

  andromeda = {
    # Keep existing mutable password from Aurora firstboot (no /etc/secrets yet).
    user.hashedPasswordFile = null;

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
      gaming.enable = true;
      vr.enable = false;
      ai.enable = true;
      podman.enable = true;
      lsw.enable = false;
      android.enable = false;
      bluetooth.enable = true;
      solaar.enable = true;
      u2f.enable = false;
      syncthing.enable = true;
      easyeffects.enable = false;
      flatpak.enable = true;
      kanata.enable = true;
      clashVerge.enable = true;
    };

    clashVerge.autoStart = true;

    theme = {
      image = inputs.wallpapers + "/wallhaven-mlrmjk.jpg";
      polarity = "dark";
    };
  };

  system.stateVersion = "26.05";
}
