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
      moonshine.enable = false;
      moonlight.enable = true;
      ai.enable = true;
      podman.enable = true;
      libvirt.enable = true;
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
      displaylink.enable = true;
      droidloom.enable = true;
    };

    droidloom.gapps = true;

    clashVerge.autoStart = true;

    gaming.mangohud.settings = {
      # Scale up for 14" HiDPI (4032x2620@2x): scales primary/secondary fonts and HUD width proportionally.
      font_scale = 1.6;
      hud_compact = true;
      round_corners = 8;

      # Laptop power telemetry via macsmc-battery.
      battery = true;
      battery_watt = true;
      battery_time = true;

      # Drop discrete AMD GPU metrics unavailable on Apple Silicon unified memory.
      vram = null;
      gpu_core_clock = null;
      gpu_mem_clock = null;
      gpu_mem_temp = null;
      gpu_fan = null;
      gpu_power = null;
      gpu_voltage = null;
      throttling_status = null;

      # Keep the overlay compact on a 14" display (avoid 10-core breakdown and extra mem rows).
      core_load = null;
      core_load_change = null;
      procmem = null;
      procmem_shared = null;
      swap = null;
      frame_timing_detailed = null;
    };

    theme = {
      image = inputs.wallpapers + "/wallhaven-mlrmjk.jpg";
      polarity = "dark";
    };
  };

  system.stateVersion = "26.05";
}
