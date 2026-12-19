# Host orion: host-specific hardware/storage and Andromeda profiles.
{
  inputs,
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
  ];

  networking.hostName = "orion";

  andromeda = {
    user.hashedPasswordFile = "/etc/secrets/nyxiz.passwd";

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
      flatpak.enable = false;
      kanata.enable = false;
      clashVerge.enable = true;
    };

    clashVerge.autoStart = false;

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
      baseWidth = 2560;
      baseHeight = 1440;
      outputWidth = 2560;
      outputHeight = 1440;
      fps = 60;
    };

    easyeffects = {
      inputDevice = "alsa_input.usb-MV-SILICON_fifine_Microphone_20190808-00.analog-stereo";
      outputDevice = "alsa_output.usb-MV-SILICON_fifine_Microphone_20190808-00.analog-stereo";
    };

    btop.disksFilter = "/ /external";
  };

  system.stateVersion = "26.11";
}
