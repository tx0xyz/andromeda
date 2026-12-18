# Declarative OBS Studio recording/streaming encoder and output path settings
# while keeping GUI docks, scenes, and cookies writable.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  obs = osConfig.andromeda.obs;
  iniFormat = pkgs.formats.ini { };
  jsonFormat = pkgs.formats.json { };
  profileDir = "${config.xdg.configHome}/obs-studio/basic/profiles/Untitled";
  basicIni = "${profileDir}/basic.ini";
  recordingsDir = "${config.home.homeDirectory}/Videos/Recordings";

  staticIni = iniFormat.generate "obs-basic.ini" {
    General.Name = "Untitled";
    Output.Mode = "Advanced";
    AdvOut = {
      Encoder = obs.streamEncoder;
      RecType = "Standard";
      RecEncoder = obs.recordEncoder;
      RecFormat2 = "hybrid_mp4";
      RecFilePath = recordingsDir;
      AudioEncoder = "libfdk_aac";
      RecAudioEncoder = "libfdk_aac";
    };
    Video = {
      BaseCX = obs.baseWidth;
      BaseCY = obs.baseHeight;
      OutputCX = obs.outputWidth;
      OutputCY = obs.outputHeight;
      FPSCommon = obs.fps;
      ScaleType = "lanczos";
    };
  };

  mkVaapiMerge =
    file: device:
    lib.optionalString (device != null) (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${profileDir}/${file}";
        staticSettings = jsonFormat.generate "obs-${file}" {
          vaapi_device = device;
        };
      }
    );
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.activation.obsConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p ${lib.escapeShellArg profileDir}
    run mkdir -p ${lib.escapeShellArg recordingsDir}
    [ -e ${lib.escapeShellArg basicIni} ] || run touch ${lib.escapeShellArg basicIni}

    run ${lib.getExe pkgs.crudini} --merge --ini-options=nospace ${lib.escapeShellArg basicIni} < ${staticIni}

    ${mkVaapiMerge "recordEncoder.json" obs.recordVaapiDevice}
    ${mkVaapiMerge "streamEncoder.json" obs.streamVaapiDevice}
  '';
}
