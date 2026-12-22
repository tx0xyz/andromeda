# Standalone Steam-independent Proton launcher with optional named profiles.
# Uses Aurora-Proton + userpages 4k on aarch64 (apollo) and GE-Proton on x86_64 (orion).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  isX86 = pkgs.stdenv.hostPlatform.isx86_64;
  isAarch64 = pkgs.stdenv.hostPlatform.isAarch64;

  protonPkg =
    if isX86 then
      pkgs.proton-ge-bin.steamcompattool
    else if pkgs ? aurora-proton then
      pkgs.aurora-proton
    else
      config.programs.steam.package.proton;

  steamRun =
    if config.programs.steam.enable then config.programs.steam.package.run else pkgs.steam.run;

  userpagesExe = lib.optionalString (isAarch64 && pkgs ? aurora-userpages) (
    lib.getExe pkgs.aurora-userpages
  );

  libxkbcommonLib = lib.optionalString isAarch64 "${pkgs.libxkbcommon}/lib/libxkbcommon.so.0";
  envExe = lib.getExe' pkgs.coreutils "env";

  gamemoderunExe = lib.optionalString config.programs.gamemode.enable (
    lib.getExe' pkgs.gamemode "gamemoderun"
  );

  protonRun = pkgs.writeShellApplication {
    name = "proton-run";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      usage() {
        cat <<'EOF'
      Usage: proton-run [OPTIONS] [--] <command|exe> [args...]

      Run Windows executables or prefix utilities through Proton without Steam.

      Options:
        -p, --profile <name|path>  Profile name (under $PROTON_RUN_HOME/prefixes/<name>)
                                   or explicit path (starts with /, ./, ../, or ~/).
                                   Defaults to $PROTON_PROFILE or "default".
        -i, --in-prefix            Run inside the prefix (shorthand for --verb runinprefix).
        -v, --verb <verb>          Proton verb: run (default), runinprefix,
                                   waitforexitandrun, destroyprefix, getcompatpath,
                                   getnativepath.
        -w, --wayland              Enable Wine Wayland driver (PROTON_ENABLE_WAYLAND=1).
        -g, --gamemode             Wrap execution with gamemoderun.
        -m, --mangohud             Enable MangoHud overlay (MANGOHUD=1).
        -l, --log                  Enable Proton debug log (PROTON_LOG=1).
            --list                 List existing profiles and exit.
            --shell                Open bash inside the Proton FHS environment.
        -h, --help                 Show this help message and exit.

      Environment overrides:
        PROTON_RUN_HOME            Base data directory (default: $XDG_DATA_HOME/proton-run
                                   or ~/.local/share/proton-run)
        PROTON_PROFILE             Default profile name or path (default: default)
        PROTON_PATH                Custom Proton directory override
        UMU_ID                     UMU game ID (default: umu-default)
      EOF
      }

      die() {
        printf 'proton-run: %s\n' "$1" >&2
        exit "''${2:-2}"
      }

      require_arg() {
        if [[ "$2" -lt 2 ]]; then
          die "option $1 requires an argument" 2
        fi
      }

      action="exec"
      profile="''${PROTON_PROFILE:-default}"
      verb="run"
      use_wayland=0
      use_gamemode=0
      use_mangohud=0
      use_log=0

      while [[ $# -gt 0 ]]; do
        case "$1" in
          -p|--profile)
            require_arg "$1" "$#"
            profile="$2"
            shift 2
            ;;
          --profile=*)
            profile="''${1#--profile=}"
            shift
            ;;
          -i|--in-prefix)
            verb="runinprefix"
            shift
            ;;
          -v|--verb)
            require_arg "$1" "$#"
            verb="$2"
            shift 2
            ;;
          --verb=*)
            verb="''${1#--verb=}"
            shift
            ;;
          -w|--wayland)
            use_wayland=1
            shift
            ;;
          -g|--gamemode)
            use_gamemode=1
            shift
            ;;
          -m|--mangohud)
            use_mangohud=1
            shift
            ;;
          -l|--log)
            use_log=1
            shift
            ;;
          --list)
            action="list"
            shift
            ;;
          --shell)
            action="shell"
            shift
            ;;
          -h|--help)
            usage
            exit 0
            ;;
          --)
            shift
            break
            ;;
          -*)
            die "unknown option: $1 (use --help for usage)" 2
            ;;
          *)
            break
            ;;
        esac
      done

      case "$verb" in
        run|runinprefix|waitforexitandrun|destroyprefix|getcompatpath|getnativepath) ;;
        *)
          die "unknown verb: $verb" 2
          ;;
      esac

      base_dir="''${PROTON_RUN_HOME:-''${XDG_DATA_HOME:-$HOME/.local/share}/proton-run}"
      prefixes_dir="$base_dir/prefixes"
      client_dir="$base_dir/client"

      if [[ "$action" == "list" ]]; then
        if [[ ! -d "$prefixes_dir" ]]; then
          printf 'No profiles found in %s\n' "$prefixes_dir" >&2
          exit 0
        fi
        shopt -s nullglob
        entries=("$prefixes_dir"/*/)
        shopt -u nullglob
        if (( ''${#entries[@]} == 0 )); then
          printf 'No profiles found in %s\n' "$prefixes_dir" >&2
          exit 0
        fi
        for entry in "''${entries[@]}"; do
          entry="''${entry%/}"
          printf '%s\n' "''${entry##*/}"
        done | sort
        exit 0
      fi

      # Match a literal leading "~/" passed by callers (e.g. -p '~/prefixes/app').
      # shellcheck disable=SC2088
      if [[ "$profile" == "~/"* ]]; then
        profile_dir="$HOME/''${profile#~/}"
      elif [[ "$profile" == /* || "$profile" == ./* || "$profile" == ../* ]]; then
        profile_dir="$profile"
      else
        if [[ -z "$profile" || "$profile" == "." || "$profile" == ".." || "$profile" == */* ]]; then
          die "invalid profile name: $profile" 2
        fi
        profile_dir="$prefixes_dir/$profile"
      fi

      if [[ "$action" == "exec" && "$verb" != "destroyprefix" && $# -eq 0 ]]; then
        die "missing command or executable (use --help for usage)" 2
      fi

      proton_dir="''${PROTON_PATH:-${protonPkg}}"
      proton_bin="$proton_dir/proton"
      if [[ ! -x "$proton_bin" ]]; then
        die "proton executable not found or not executable: $proton_bin" 1
      fi

      ${lib.optionalString (userpagesExe != "") ''
        if ! "${userpagesExe}" 4k true 2>/dev/null; then
          die "4 KiB process pages are unavailable; ensure kernel parameter user4k=on is active" 2
        fi

        export FEX_DISABLETELEMETRY="''${FEX_DISABLETELEMETRY-1}"
        export FEX_PROFILESTATS="''${FEX_PROFILESTATS-0}"
        export FEX_X87REDUCEDPRECISION="''${FEX_X87REDUCEDPRECISION-0}"
        export PROTON_ENABLE_NVAPI="''${PROTON_ENABLE_NVAPI-0}"
        export PROTON_USE_XALIA="''${PROTON_USE_XALIA-0}"

        if [[ "''${AURORA_VKD3D_FORCE_HOST_CACHED:-1}" != "0" ]]; then
          if [[ -z "''${VKD3D_CONFIG+x}" ]]; then
            export VKD3D_CONFIG="force_host_cached"
          elif [[ -n "$VKD3D_CONFIG" ]]; then
            case ",$VKD3D_CONFIG," in
              *,force_host_cached,*|*,no_force_host_cached,*) ;;
              *) export VKD3D_CONFIG="$VKD3D_CONFIG,force_host_cached" ;;
            esac
          fi
        fi
      ''}

      mkdir -p -- "$profile_dir" "$client_dir"
      profile_dir="$(realpath -- "$profile_dir")"
      client_dir="$(realpath -- "$client_dir")"

      ulimit -Sn "$(ulimit -Hn)" 2>/dev/null || true

      export STEAM_COMPAT_DATA_PATH="$profile_dir"
      export STEAM_COMPAT_CLIENT_INSTALL_PATH="$client_dir"
      export UMU_ID="''${UMU_ID:-umu-default}"
      export PYTHONDONTWRITEBYTECODE=1

      if (( use_wayland )); then
        export PROTON_ENABLE_WAYLAND=1
      fi
      if (( use_mangohud )); then
        export MANGOHUD=1
      fi
      if (( use_log )); then
        log_dir="''${PROTON_LOG_DIR:-$profile_dir}"
        export PROTON_LOG=1
        export PROTON_LOG_DIR="$log_dir"
        printf 'proton-run: logging enabled in %s\n' "$log_dir" >&2
      fi

      cmd=("${lib.getExe steamRun}")
      ${lib.optionalString (userpagesExe != "") ''
        cmd+=("${userpagesExe}" 4k)
      ''}

      if [[ "$action" == "shell" ]]; then
        export WINEPREFIX="$profile_dir/pfx"
        export PATH="$proton_dir/files/bin:$PATH"
        exec "''${cmd[@]}" bash "$@"
      fi

      ${lib.optionalString (libxkbcommonLib != "") ''
        proton_ld_preload="${libxkbcommonLib}"
        if [[ -n "''${LD_PRELOAD:-}" ]]; then
          case ":$LD_PRELOAD:" in
            *":${libxkbcommonLib}:"*) proton_ld_preload="$LD_PRELOAD" ;;
            *) proton_ld_preload="${libxkbcommonLib}:$LD_PRELOAD" ;;
          esac
        fi
        cmd+=("${envExe}" "LD_PRELOAD=$proton_ld_preload")
      ''}

      if (( use_gamemode )); then
        ${
          if gamemoderunExe != "" then
            ''
              cmd+=("${gamemoderunExe}")
            ''
          else
            ''
              die "gamemode is not enabled on this host" 1
            ''
        }
      fi

      if [[ "$verb" == "run" || "$verb" == "waitforexitandrun" ]] && [[ $# -gt 0 ]] && [[ -e "$1" ]]; then
        target="$(realpath -- "$1")"
        shift
        set -- "$target" "$@"
        if [[ -z "''${STEAM_COMPAT_INSTALL_PATH:-}" ]]; then
          target_dir="$(dirname -- "$target")"
          export STEAM_COMPAT_INSTALL_PATH="$target_dir"
        fi
      fi

      cmd+=("$proton_bin" "$verb")
      exec "''${cmd[@]}" "$@"
    '';
  };
in
lib.mkIf config.andromeda.profiles.gaming.enable {
  environment.systemPackages = [ protonRun ];
}
