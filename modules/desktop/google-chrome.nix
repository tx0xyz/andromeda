# Google Chrome web browser, run inside Firejail with a filtered session D-Bus
# and read-only access to ChatGPT's native messaging host cache.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  chromeExe = "${lib.getBin pkgs.google-chrome}/bin/google-chrome-stable";
in
lib.mkIf (config.andromeda.profiles.desktop.enable && pkgs.stdenv.hostPlatform.isx86_64) {
  andromeda.unfreePackages = [ "google-chrome" ];

  # System-wide Chromium/Chrome managed policies (/etc/opt/chrome/policies/managed/).
  programs.chromium = {
    enable = true;
    extraOpts = {
      MetricsReportingEnabled = false;
      PasswordManagerEnabled = false;
      AutofillCreditCardEnabled = false;
      PrivacySandboxPromptEnabled = false;
      DefaultBrowserSettingEnabled = false;
    };
  };

  andromeda.firejail.apps.google-chrome = {
    package = pkgs.google-chrome;
    baseProfile = "google-chrome.profile";
    # ChatGPT Chrome integration: allow Chrome to execute the native messaging
    # host (com.openai.codexextension) installed by ChatGPT under ~/.codex or
    # ~/.cache/chatgpt while keeping both directories read-only to Chrome.
    preLines = lib.optionalString config.andromeda.profiles.ai.enable ''
      ignore private-cache
      ignore noexec ''${HOME}

      noblacklist ''${HOME}/.codex/plugins/cache
      noblacklist ''${HOME}/.cache/chatgpt
      mkdir ''${HOME}/.codex/plugins/cache
      mkdir ''${HOME}/.cache/chatgpt
      whitelist ''${HOME}/.codex/plugins/cache
      whitelist ''${HOME}/.cache/chatgpt
      read-only ''${HOME}/.codex/plugins/cache
      read-only ''${HOME}/.cache/chatgpt
    '';
    dbusOwn = [ "org.mpris.MediaPlayer2.chromium.*" ];
    extraDbusTalk = [
      "org.freedesktop.ScreenSaver"
      "org.freedesktop.secrets"
    ];
    binaries = {
      google-chrome-stable = {
        executable = chromeExe;
        desktop = "${pkgs.google-chrome}/share/applications/google-chrome.desktop";
      };
      google-chrome = {
        executable = chromeExe;
        desktop = "${pkgs.google-chrome}/share/applications/com.google.Chrome.desktop";
      };
    };
  };
}
