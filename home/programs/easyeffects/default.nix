# EasyEffects: declarative presets and KConfig settings via Home Manager.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.easyeffects.enable {
  services.easyeffects = {
    enable = true;
    preset.input = "voice";

    extraPresets = {
      voice = builtins.fromJSON (builtins.readFile ./input/voice.json);
      main = builtins.fromJSON (builtins.readFile ./input/main.json);
    };

    settings = {
      StreamInputs = {
        inputDevice = "alsa_input.usb-MV-SILICON_fifine_Microphone_20190808-00.analog-stereo";
      };
      StreamOutputs = {
        outputDevice = "alsa_output.usb-MV-SILICON_fifine_Microphone_20190808-00.analog-stereo";
      };
      Window.autostartOnLogin = true;
    };
  };
}
