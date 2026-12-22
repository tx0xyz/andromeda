# Moonshine headless game streaming server for Moonlight clients.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.andromeda.moonshine;
  user = config.andromeda.user.name;
  hostName = config.networking.hostName;
  domain = config.networking.domain;
  gamingEnabled = config.andromeda.profiles.gaming.enable;
  gamesDir = config.andromeda.gaming.gamesDir;
  isX86 = pkgs.stdenv.hostPlatform.isx86_64;

  # Match home/programs/heroic.nix so Nix shares the exact same derivation.
  heroicPkg = pkgs.heroic.override {
    extraPkgs = p: [
      p.gamemode
      p.mangohud
    ];
  };

  # Steam allows only one instance per user; gracefully close any desktop Steam
  # before starting Steam inside Moonshine's isolated compositor.
  stopDesktopSteam = pkgs.writeShellApplication {
    name = "moonshine-stop-desktop-steam";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.procps
      config.programs.steam.package
    ];
    text = ''
      uid="$(id -u)"
      if pgrep -u "$uid" -x steam >/dev/null; then
        steam -shutdown >/dev/null 2>&1 || true
        for _ in $(seq 1 30); do
          if ! pgrep -u "$uid" -x steam >/dev/null; then
            break
          fi
          sleep 1
        done
      fi
    '';
  };

  appEnv = lib.optionalAttrs (cfg.vkDeviceSelect != null) {
    MESA_VK_DEVICE_SELECT = cfg.vkDeviceSelect;
  };
in
lib.mkIf config.andromeda.profiles.moonshine.enable {
  services.moonshine = {
    enable = true;
    inherit user;
    inherit (cfg) firewallInterfaces;

    environment = appEnv;

    extraPackages = [
      pkgs.moonshine
    ]
    ++ lib.optionals gamingEnabled [
      config.programs.steam.package
      pkgs.gamemode
      pkgs.mangohud
      pkgs.gamescope
    ]
    ++ lib.optionals (gamingEnabled && isX86) [ heroicPkg ];

    settings = {
      name = hostName;
      # Dual-stack IPv4 + IPv6 (Moonshine disables IPV6_V6ONLY when bound to "::").
      address = "::";
      inhibit_sleep = true;

      ui = {
        enabled = true;
        port = 47990;
        streaming = true;
        allowed_networks = cfg.allowedNetworks;
        allowed_hosts = [
          "${hostName}.local"
        ]
        ++ lib.optional (domain != null) "${hostName}.${domain}";
      };

      application = lib.optionals gamingEnabled [
        (
          {
            title = "Steam";
            command = [
              "steam"
              "-steamos3"
              "steam://open/bigpicture"
            ];
            steam_integration = true;
            pre_command = [ [ (lib.getExe stopDesktopSteam) ] ];
          }
          // lib.optionalAttrs (appEnv != { }) { env = appEnv; }
        )
      ];

      application_scanner =
        lib.optionals gamingEnabled [
          (
            {
              type = "steam";
              # Parses steamapps/libraryfolders.vdf automatically (picks up /games/SteamLibrary).
              library = "$HOME/.local/share/Steam";
              command = [
                "steam"
                "-steamos3"
                "-bigpicture"
                "steam://rungameid/{game_id}"
              ];
              pre_command = [ [ (lib.getExe stopDesktopSteam) ] ];
            }
            // lib.optionalAttrs (appEnv != { }) { env = appEnv; }
          )
        ]
        ++ lib.optionals (gamingEnabled && isX86) [
          (
            {
              type = "heroic";
              command = [
                "heroic"
                "--no-gui"
                "heroic://launch?appName={app_name}&runner={runner}"
              ];
            }
            // lib.optionalAttrs (appEnv != { }) { env = appEnv; }
          )
        ];
    }
    // lib.optionalAttrs (cfg.maxPacketSize != null) {
      stream.video.max_packet_size = cfg.maxPacketSize;
    };
  };

  # Order Moonshine after /games mounts (alphacrypt, nofail) without hard-failing
  # if the secondary data drive is unavailable.
  systemd.services."moonshine@${user}".unitConfig.WantsMountsFor = lib.mkIf (
    gamesDir != null
  ) gamesDir;
}
