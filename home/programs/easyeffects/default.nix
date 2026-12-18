# EasyEffects: declarative presets and KConfig settings via Home Manager.
{ lib, osConfig, ... }:
let
  eeCfg = osConfig.andromeda.easyeffects;
in
lib.mkIf osConfig.andromeda.profiles.easyeffects.enable {
  services.easyeffects = {
    enable = true;
    preset.input = "voice";

    extraPresets = {
      voice = builtins.fromJSON (builtins.readFile ./input/voice.json);
      main = builtins.fromJSON (builtins.readFile ./input/main.json);
    };

    settings =
      lib.optionalAttrs (eeCfg.inputDevice != null) {
        StreamInputs.inputDevice = eeCfg.inputDevice;
      }
      // lib.optionalAttrs (eeCfg.outputDevice != null) {
        StreamOutputs.outputDevice = eeCfg.outputDevice;
      };
  };
}
