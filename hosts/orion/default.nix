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
      moonshine.enable = true;
      moonlight.enable = true;
      ai.enable = true;
      podman.enable = true;
      libvirt.enable = true;
      accelVirt.enable = true;
      android.enable = true;
      bluetooth.enable = true;
      solaar.enable = true;
      u2f.enable = true;
      syncthing.enable = true;
      easyeffects.enable = true;
      flatpak.enable = false;
      kanata.enable = false;
      clashVerge.enable = true;
      displaylink.enable = false;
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

    moonshine = {
      firewallInterfaces = [
        "enp14s0"
        "wlp15s0"
      ];
      allowedNetworks = [
        "127.0.0.1/32"
        "::1/128"
        "10.0.0.0/24"
        "172.16.7.0/24"
        "fd99:5f6c:eefb::/48"
      ];
      # Pin compositor, Vulkan Video encoder, and streamed games to the
      # discrete RX 9070 (03:00.0) instead of the Raphael 610M iGPU (12:00.0).
      vkDeviceSelect = "1002:7550!";
      # Clamp video shard payload so encrypted UDP GSO packets (~1276B IPv4 / ~1296B IPv6)
      # fit inside wgin WireGuard over pptp-convex (MTU 1420, outer WG overhead 60B)
      # without triggering DF/PMTU drops on ursa.
      maxPacketSize = 1200;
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
