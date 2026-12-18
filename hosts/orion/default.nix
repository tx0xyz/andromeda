# Host orion: host-specific hardware/storage, Andromeda profiles, and shared modules.
{
  inputs,
  umport,
  ...
}:
{
  imports = [
    # Host-specific (unique to this physical machine).
    ./dms.nix
    ./hardware-configuration.nix
    ./hardware.nix
    ./monitors.nix
    ./storage.nix

    # Home-manager wiring and per-user config (home/).
    ../../home
  ]
  # Shared system policy: every .nix file under modules/ is imported.
  ++ umport { path = ../../modules; };

  networking.hostName = "orion";
  networking.domain = "lan";
  nixpkgs.hostPlatform = "x86_64-linux";

  andromeda = {
    user = {
      name = "nyxiz";
      uid = 1000;
      hashedPasswordFile = "/etc/secrets/nyxiz.passwd";
      authorizedKeys = [
        # priv-infra
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFRkzEj6ookNFrjGAh0ExzaLZ8P5V3PKkqJNnyfmjhVn tx0@apollo"
      ];
      vault.enable = true;
    };

    boot = {
      secureBoot.enable = true;
      zenKernel.enable = true;
      tmpfs.enable = true;
      plymouth.enable = true;
    };

    profiles = {
      desktop.enable = true;
      gaming.enable = true;
      vr.enable = true;
      ai.enable = true;
      podman.enable = true;
      lsw.enable = true;
      android.enable = true;
      bluetooth.enable = true;
      solaar.enable = true;
      u2f.enable = true;
      syncthing.enable = true;
      easyeffects.enable = true;
    };

    theme = {
      image = inputs.wallpapers + "/wallhaven-mlrmjk.jpg";
      polarity = "dark";
    };

    gaming = {
      gamesDir = "/games";
      # Portability blocker on non-AMD / aarch64 hosts; keep host-specific here.
      amdGpuDevice = 0;
    };

    obs = {
      recordEncoder = "av1_ffmpeg_vaapi_tex";
      streamEncoder = "ffmpeg_vaapi_tex";
      recordVaapiDevice = "/dev/dri/by-path/pci-0000:03:00.0-render";
      streamVaapiDevice = "/dev/dri/by-path/pci-0000:12:00.0-render";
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

  system.stateVersion = "26.11";
}
