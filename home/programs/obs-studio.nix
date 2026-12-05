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
  crudini = lib.getExe pkgs.crudini;
  jsonFormat = pkgs.formats.json { };
  profileDir = "${config.xdg.configHome}/obs-studio/basic/profiles/Untitled";
  basicIni = "${profileDir}/basic.ini";
  recordingsDir = "${config.home.homeDirectory}/Videos/Recordings";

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

    run ${crudini} --set ${lib.escapeShellArg basicIni} General Name Untitled
    run ${crudini} --set ${lib.escapeShellArg basicIni} Output Mode Advanced
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut Encoder ${lib.escapeShellArg obs.streamEncoder}
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut RecType Standard
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut RecEncoder ${lib.escapeShellArg obs.recordEncoder}
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut RecFormat2 hybrid_mp4
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut RecFilePath ${lib.escapeShellArg recordingsDir}
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut AudioEncoder libfdk_aac
    run ${crudini} --set ${lib.escapeShellArg basicIni} AdvOut RecAudioEncoder libfdk_aac
    run ${crudini} --set ${lib.escapeShellArg basicIni} Video BaseCX 2560
    run ${crudini} --set ${lib.escapeShellArg basicIni} Video BaseCY 1440
    run ${crudini} --set ${lib.escapeShellArg basicIni} Video OutputCX 2560
    run ${crudini} --set ${lib.escapeShellArg basicIni} Video OutputCY 1440
    run ${crudini} --set ${lib.escapeShellArg basicIni} Video FPSCommon 60
    run ${crudini} --set ${lib.escapeShellArg basicIni} Video ScaleType lanczos

    ${mkVaapiMerge "recordEncoder.json" obs.recordVaapiDevice}
    ${mkVaapiMerge "streamEncoder.json" obs.streamVaapiDevice}
  '';
}
