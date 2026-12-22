# Shared Andromeda option schema for multi-host and multi-profile composition.
{ lib, pkgs, ... }:
let
  inherit (lib) mkEnableOption mkOption types;
  jsonType = (pkgs.formats.json { }).type;
in
{
  options.andromeda = {
    user = {
      name = mkOption {
        type = types.str;
        default = "nyxiz";
        description = "Primary login username.";
      };
      uid = mkOption {
        type = types.int;
        default = 1000;
        description = "Primary user UID.";
      };
      hashedPasswordFile = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Path to out-of-store hashed password file.";
      };
      authorizedKeys = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "SSH authorized keys for the primary user.";
      };
      vault = {
        enable = mkEnableOption "symlink personal data and XDG user dirs into /vault";
        path = mkOption {
          type = types.str;
          default = "/vault";
          description = "Mount path of the shared personal vault.";
        };
      };
    };

    boot = {
      loader = mkOption {
        type = types.enum [
          "systemd-boot"
          "grub"
        ];
        default = "systemd-boot";
        description = "UEFI bootloader to use when Secure Boot is disabled.";
      };
      efiSysMountPoint = mkOption {
        type = types.str;
        default = "/boot";
        description = "Mount point of the EFI System Partition.";
      };
      secureBoot.enable = mkEnableOption "Secure Boot via Lanzaboote";
      zenKernel.enable = mkEnableOption "Zen kernel instead of the default Linux kernel";
      tmpfs.enable = mkEnableOption "mount /tmp on tmpfs";
      plymouth = {
        enable = mkEnableOption "Plymouth boot splash";
        theme = mkOption {
          type = types.str;
          default = "bgrt";
          description = "Plymouth theme name.";
        };
      };
    };

    profiles = {
      desktop.enable = mkEnableOption "Hyprland + DMS desktop environment and GUI apps";
      gaming.enable = mkEnableOption "Steam, Gamescope, Gamemode, MangoHud, Heroic, PineconeMC";
      vr.enable = mkEnableOption "WiVRn OpenXR VR streaming";
      moonshine.enable = mkEnableOption "Moonshine headless game streaming server for Moonlight clients";
      moonlight.enable = mkEnableOption "Moonlight Qt game streaming client";
      ai.enable = mkEnableOption "AI coding agents (Antigravity, Codex, T3 Code)";
      podman.enable = mkEnableOption "Podman container engine";
      libvirt.enable = mkEnableOption "libvirtd, QEMU/KVM, and virt-manager virtualization stack";
      lsw.enable = mkEnableOption "LSW (accel-virt GPU Windows VM stack on libvirtd)";
      android.enable = mkEnableOption "Android Studio and SDK";
      bluetooth.enable = mkEnableOption "Bluetooth stack";
      solaar.enable = mkEnableOption "Logitech Solaar";
      u2f.enable = mkEnableOption "FIDO2/U2F PAM login authentication";
      syncthing.enable = mkEnableOption "Syncthing continuous file synchronization";
      easyeffects.enable = mkEnableOption "EasyEffects audio processing with host microphone presets";
      flatpak.enable = mkEnableOption "Flatpak application sandbox";
      kanata.enable = mkEnableOption "Kanata keyboard remapper (Apple Fn layout toggle and Ctrl<->Caps swap)";
      clashVerge.enable = mkEnableOption "Clash Verge Rev (mihomo) proxy client with TUN service mode";
      displaylink.enable = mkEnableOption "DisplayLink USB graphics support (EVDI kernel module and DisplayLinkManager)";
    };

    monitors = {
      greeterLua = mkOption {
        type = types.lines;
        default = ''hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })'';
        description = "Monitor definitions for greetd/dux-greeter Hyprland config.";
      };
      workspaceRules = mkOption {
        type = types.listOf types.attrs;
        default = [ ];
        description = "Hyprland monitor-to-workspace rules.";
      };
    };

    dms = {
      settings = mkOption {
        type = jsonType;
        default = { };
        description = "Per-host top-level DMS settings merged on top of home/programs/dms/settings.nix.";
      };
      barOverrides = mkOption {
        type = jsonType;
        default = { };
        description = "Per-host overrides merged into the primary DMS bar (barConfigs[0]).";
      };
      lockScreenPositions = mkOption {
        type = jsonType;
        default = { };
        description = "Per-host DMS lock screen widget positions.";
      };
      brightnessDevice = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Backlight or DDC device name written to the DMS controlCenterWidgets brightnessSlider.";
      };
    };

    unfreePackages = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "List of unfree package names allowed by allowUnfreePredicate.";
    };

    solaar.devices = mkOption {
      type = types.attrsOf (types.attrsOf types.str);
      default = { };
      description = "Declarative Logitech device settings applied via `solaar config <device> <key> <value>`.";
    };

    gaming = {
      gamesDir = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Root directory for game installations (defaults to ~/Games when null).";
      };
      # Portability note: AMD/x86_64-specific (sysfs amdgpu + gpu_device index).
      # Keep null on non-AMD, laptop, and aarch64 hosts.
      amdGpuDevice = mkOption {
        type = types.nullOr types.int;
        default = null;
        description = "AMD GPU device index for GameMode GPU performance tuning (null disables GPU tuning; x86_64/AMD-only).";
      };
      pineconemc = {
        minMemAlloc = mkOption {
          type = types.int;
          default = 512;
          description = "Minimum JVM heap size in MiB for PineconeMC (ElyPrismLauncher).";
        };
        maxMemAlloc = mkOption {
          type = types.int;
          default = 10240;
          description = "Maximum JVM heap size in MiB for PineconeMC (ElyPrismLauncher).";
        };
      };
      mangohud = {
        settings = mkOption {
          type = types.attrsOf (
            types.nullOr (
              types.oneOf [
                types.bool
                types.int
                types.float
                types.str
                types.path
                (types.listOf (
                  types.oneOf [
                    types.int
                    types.str
                  ]
                ))
              ]
            )
          );
          default = { };
          description = "Per-host MangoHud settings merged on top of home/programs/mangohud.nix defaults (set a key to null to omit it).";
        };
      };
    };

    obs = {
      recordEncoder = mkOption {
        type = types.str;
        default = "x264";
        description = "OBS Advanced Output recording encoder.";
      };
      streamEncoder = mkOption {
        type = types.str;
        default = "x264";
        description = "OBS Advanced Output streaming encoder.";
      };
      recordVaapiDevice = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "DRM render node path written to OBS recordEncoder.json when set.";
      };
      streamVaapiDevice = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "DRM render node path written to OBS streamEncoder.json when set.";
      };
      baseWidth = mkOption {
        type = types.int;
        default = 1920;
        description = "OBS base (canvas) video width in pixels.";
      };
      baseHeight = mkOption {
        type = types.int;
        default = 1080;
        description = "OBS base (canvas) video height in pixels.";
      };
      outputWidth = mkOption {
        type = types.int;
        default = 1920;
        description = "OBS scaled (output) video width in pixels.";
      };
      outputHeight = mkOption {
        type = types.int;
        default = 1080;
        description = "OBS scaled (output) video height in pixels.";
      };
      fps = mkOption {
        type = types.int;
        default = 60;
        description = "OBS video frame rate (FPS).";
      };
    };

    easyeffects = {
      inputDevice = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "PipeWire/ALSA input device name for EasyEffects.";
      };
      outputDevice = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "PipeWire/ALSA output device name for EasyEffects.";
      };
    };

    btop.disksFilter = mkOption {
      type = types.str;
      default = "";
      description = "Mountpoint filter passed to btop disks_filter.";
    };

    keyboard = {
      kbOptions = mkOption {
        type = types.str;
        default = "grp:caps_toggle";
        description = "Default XKB options passed to Hyprland, dux-greeter, and xserver.xkb.";
      };
      deviceKbOptions = mkOption {
        type = types.attrsOf types.str;
        default = { };
        description = "Per-device Hyprland XKB options overrides keyed by Hyprland input device name (e.g. `kanata`).";
      };
    };

    clashVerge = {
      autoStart = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to launch Clash Verge Rev automatically on graphical session login (with silent start to tray).";
      };
    };

    displaylink = {
      initialDeviceCount = mkOption {
        type = types.ints.unsigned;
        default = 2;
        description = "Number of EVDI DRM devices pre-allocated at module load for Wayland/Hyprland hotplug (0 for dynamic allocation).";
      };
    };

    moonshine = {
      firewallInterfaces = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Network interfaces on which to open Moonshine/Moonlight streaming and web UI ports.";
      };
      allowedNetworks = mkOption {
        type = types.listOf types.str;
        default = [
          "127.0.0.1/32"
          "::1/128"
        ];
        description = "CIDR address ranges allowed to access Moonshine's web control panel and browser streaming (:47990).";
      };
      vkDeviceSelect = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Optional MESA_VK_DEVICE_SELECT value (e.g. '1002:7550!') pinning Moonshine and its launched games to a specific Vulkan GPU.";
      };
    };

    theme = {
      enable = mkOption {
        type = types.bool;
        default = false;
        internal = true;
        description = "Whether Andromeda system theming is active (desktop profile + theme image set).";
      };
      image = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = "Wallpaper image used by matugen and Stylix to generate the system theme.";
      };
      polarity = mkOption {
        type = types.enum [
          "dark"
          "light"
        ];
        default = "dark";
        description = "Color scheme polarity passed to matugen and Stylix.";
      };
      schemeType = mkOption {
        type = types.str;
        default = "scheme-tonal-spot";
        description = "Material You scheme type passed to `matugen --type`.";
      };
      material = mkOption {
        type = types.attrs;
        default = { };
        internal = true;
        description = "Native Material 3 palettes ({ dark, light }) generated by matugen at build time.";
      };
      transparency = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable native app transparency and Hypr-DarkWindow chromakey background shader.";
        };
        opacity = mkOption {
          type = types.float;
          default = 0.80;
          description = "Target background opacity (0.0..1.0) shared across terminal, Darkly, Zathura, and the chromakey shader.";
        };
        shader = {
          enable = mkOption {
            type = types.bool;
            default = true;
            description = "Enable Hypr-DarkWindow chromakey shader for apps without native transparency.";
          };
          similarity = mkOption {
            type = types.float;
            default = 0.035;
            description = "RGB distance threshold for matching Material 3 background surfaces.";
          };
          smoothness = mkOption {
            type = types.float;
            default = 0.025;
            description = "Smoothstep feather width around chromakey thresholds.";
          };
          neutralMaxLuma = mkOption {
            type = types.float;
            default = 0.16;
            description = "Maximum relative luminance for keying unthemed dark neutral backgrounds (roughly #000000-#282828).";
          };
          neutralMaxSat = mkOption {
            type = types.float;
            default = 0.06;
            description = "Maximum RGB channel spread (max-min) for keying unthemed dark neutral backgrounds.";
          };
          excludeClasses = mkOption {
            type = types.listOf types.str;
            default = [
              "kitty"
              "org\\.kde\\.dolphin"
              "org\\.pwmt\\.zathura"
              "mpv"
              "org\\.gnome\\.Loupe"
              "com\\.obsproject\\.Studio"
              "steam"
              "gamescope"
              "dev\\.duxlabs\\.shell"
              "com\\.danklinux\\.dms"
            ];
            description = "Window class regexes excluded from the automatic chromakey shader rule.";
          };
        };
      };
    };
  };
}
