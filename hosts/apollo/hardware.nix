# Hardware support for apollo (Apple MacBook Pro 14" M1 Pro, j314s / t6000)
# on root nixpkgs via Aurora's decoupled hardware module + composed Apple modules.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  auroraPkgs = inputs.aurora.packages.${system};
  auroraGlibcVersion = inputs.aurora.inputs.nixpkgs.legacyPackages.${system}.glibc.version;

  bootSplash = import "${inputs.aurora}/modules/boot-splash.nix";
  bootSplashCompat =
    {
      config,
      lib,
      pkgs,
      ...
    }@args:
    bootSplash (
      args
      // {
        config = config // {
          aurora = (config.aurora or { }) // {
            desktop = "minimal";
          };
        };
      }
    );

  fexMesa = import "${inputs.aurora}/modules/fex-mesa.nix";
  fexMesaCompat =
    {
      config,
      lib,
      pkgs,
      utils,
      ...
    }@args:
    fexMesa (
      args
      // {
        pkgs = pkgs // {
          mesa = config.aurora.hardware.packages.mesa;
        };
      }
    );

  auroraFlatpak = import "${inputs.aurora}/modules/flatpak.nix";
  flatpakCompat =
    {
      config,
      lib,
      pkgs,
      ...
    }@args:
    auroraFlatpak (
      args
      // {
        config = config // {
          aurora = (config.aurora or { }) // {
            desktop = "custom";
          };
        };
        pkgs = pkgs // {
          mesa = config.aurora.hardware.packages.mesa;
        };
      }
    );

  auroraAdditiveOverlay =
    final: prev:
    let
      aPkgs = inputs.aurora.packages.${prev.stdenv.hostPlatform.system};
      aOverlay = inputs.aurora.overlays.default final prev;
    in
    {
      # Prebuilt & signed in https://pkgs.aurorasilicon.org/nixos-aurora/cache
      m1n1 = aPkgs.aura;
      uboot-asahi = aPkgs.uboot;
      aurora-sep = aPkgs.sep;
      aurora-xart = aPkgs.xart;
      aurora-sep-sk = aPkgs.sep-sk;
      aurora-sep-host-state = aPkgs.sep-host-state;
      aurora-fido = aPkgs.fido;
      aurora-power-budget = aPkgs.power-budget;
      aurora-btsync = aPkgs.btsync;
      aurora-cec = aPkgs.cec;
      aurora-camera-denoise = aPkgs.camera-denoise;
      aurora-camera-denoise-framing = aPkgs.camera-denoise-framing;
      plymouth-theme-aurora = aPkgs.plymouth-theme-aurora;
      libfprint = aPkgs.libfprint;
      fprintd = aPkgs.fprintd;
      # Variant B: keep Aurora's 7 Apple trackpad patches (rebuilds only aquamarine/hyprland/hyprcapture/weston/zathura).
      libinput = aPkgs.libinput;
      # Aurora gaming, x86 emulation, and Flatpak graphics providers.
      # Match apollo's eDP-1 scale = 2 under Hyprland's xwayland.force_zero_scaling:
      # native ARM64 Steam (vgui2_s.so + libSDL3.so.0) reads GDK_SCALE.
      steam = aPkgs.steam.override {
        extraEnv = {
          GDK_SCALE = "2";
        };
      };
      aurora-proton = aPkgs.proton;
      aurora-userpages = aPkgs.userpages;
      fex = aPkgs.fex;
      aurora-fex-mesa = aPkgs.fex-mesa;
      aurora-flatpak-gl = aPkgs.flatpak-gl;

      # Small unexported Aurora packages evaluated lazily against host pkgs
      # (matches host PAM/Python ABI, ~1-2s local build).
      inherit (aOverlay) aurora-touchid-rearm aurora-stage2;
    };
in
{
  imports = [
    inputs.aurora.nixosModules.hardware
    inputs.aurora.nixosModules.installed
    "${inputs.aurora}/modules/sep.nix"
    "${inputs.aurora}/modules/fido.nix"
    "${inputs.aurora}/modules/power-budget.nix"
    "${inputs.aurora}/modules/btsync.nix"
    "${inputs.aurora}/modules/cec.nix"
    "${inputs.aurora}/modules/camera-denoise.nix"
    "${inputs.aurora}/modules/system-fixes.nix"
    "${inputs.aurora}/modules/nixpkgs-grub.nix"
    "${inputs.aurora}/modules/dbus.nix"
    "${inputs.aurora}/modules/steam.nix"
    bootSplashCompat
    fexMesaCompat
    flatpakCompat
  ];

  # Minimal option shims expected by aurora.nixosModules.installed without
  # pulling in apple-silicon.nixosModules.default.
  options = {
    boot.m1n1CustomLogo = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Optional custom m1n1 boot logo (compat shim for aurora.nixosModules.installed).";
    };
    boot.m1n1ExtraOptions = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Extra m1n1 options appended to Stage 2 boot.bin (compat shim).";
    };
    hardware.asahi.pkgs.uboot-asahi = lib.mkOption {
      type = lib.types.package;
      default = config.aurora.hardware.packages.uboot;
      description = "Cached Aurora U-Boot package (compat shim for aurora.nixosModules.installed).";
    };
  };

  config = {
    assertions = [
      {
        assertion = lib.versionAtLeast pkgs.glibc.version auroraGlibcVersion;
        message = "apollo host nixpkgs glibc (${pkgs.glibc.version}) must be >= Aurora's glibc (${auroraGlibcVersion}) for binary-cached Mesa/PipeWire/fprintd/libinput ABI compatibility.";
      }
    ];

    nixpkgs.overlays = [ auroraAdditiveOverlay ];

    # Scoped service package overrides (100% Aurora binary cache, zero downstream rebuilds).
    services.fprintd.package = auroraPkgs.fprintd;
    services.upower = {
      enable = true;
      package = auroraPkgs.upower;
    };
    services.power-profiles-daemon.package = auroraPkgs.power-profiles-daemon;
    boot.plymouth.package = auroraPkgs.plymouth;

    # Missing conveniences from aurora.nixosModules.default.
    services.hardware.bolt.enable = true;
    nix.settings.http-connections = lib.mkDefault 8;
    # Workaround for nixpkgs out-of-tree modules (v4l2loopback, evdi) + Aurora's
    # signed kernel modules: Kbuild strips and signs *.ko via kmodigest during
    # installPhase, then stdenv's fixupPhase strips *.ko a second time and
    # truncates the appended PKCS#7 trailer, failing Aurora's verify-modules.py
    # in linux-image.
    boot.kernelPackages =
      (inputs.aurora.inputs.nixpkgs.legacyPackages.${system}.linuxPackagesFor
        config.aurora.hardware.packages.kernel
      ).extend
        (
          _final: prev: {
            v4l2loopback = prev.v4l2loopback.overrideAttrs (old: {
              stripExclude = (old.stripExclude or [ ]) ++ [ "*.ko" ];
            });
            evdi = prev.evdi.overrideAttrs (old: {
              stripExclude = (old.stripExclude or [ ]) ++ [ "*.ko" ];
              # Aurora builds kernel modules with Clang/LLVM (aurora-kernel-cc):
              # strip GCC's -Werror=discarded-qualifiers from EVDI's Makefile and
              # relax Clang's -Wvla-cxx-extension error in pyevdi.
              env = (old.env or { }) // {
                CXXFLAGS = "-Wno-error -Wno-vla-cxx-extension";
              };
              postPatch = (old.postPatch or "") + ''
                substituteInPlace Makefile \
                  --replace-fail "-Werror=discarded-qualifiers" ""
              '';
            });
          }
        );
    boot.kernelPatches = [
      {
        name = "android-rust-binder";
        patch = null;
        structuredExtraConfig = with lib.kernel; {
          # Rust Android Binder IPC (replaces deprecated C implementation).
          # In Linux 7.3 Kconfig, ANDROID_BINDERFS depends on the C driver
          # (ANDROID_BINDER_IPC) and is mutually exclusive with ANDROID_BINDER_IPC_RUST.
          ANDROID_BINDER_IPC = no;
          ANDROID_BINDER_IPC_RUST = yes;
          ANDROID_BINDER_DEVICES = freeform ''"binder,hwbinder,vndbinder"'';
          # Legacy cgroup v1 cpuset controller used by Droidloom/Android task
          # profiles for P-core / E-core thread placement.
          CPUSETS_V1 = yes;
        };
      }
    ];
    boot.kernelParams = [
      "rd.udev.log_level=3"
      "udev.log_level=3"
      "systemd.show_status=auto"
    ];
    environment.extraInit = ''
      export GST_VA_ALL_DRIVERS="''${GST_VA_ALL_DRIVERS:-1}"
    '';
    environment.etc."environment.d/60-aurora-vaapi.conf".text = ''
      GST_VA_ALL_DRIVERS=''${GST_VA_ALL_DRIVERS:-1}
    '';

    environment.systemPackages = [ pkgs.fex ];

    aurora = {
      fido.enable = true;
      cameraDenoise.framing.enable = false;
      fexMesa.enable = true;
      flatpak.enable = config.andromeda.profiles.flatpak.enable;
      update.flake = "/etc/nixos#apollo";
    };

    # Apple Silicon GameMode defaults from Aurora's gamemode.nix (keep schedutil
    # governor and pin games to P-cores).
    programs.gamemode.settings = lib.mkIf config.programs.gamemode.enable {
      general = {
        desiredgov = lib.mkDefault "schedutil";
        defaultgov = lib.mkDefault "schedutil";
      };
      cpu = {
        pin_cores = lib.mkDefault "yes";
        park_cores = lib.mkDefault "no";
      };
    };
  };
}
