# Notch-aware top DMS bar layout for apollo (MacBook Pro 14", j314s).
let
  baseSettings = builtins.fromJSON (builtins.readFile ../../home/programs/dms/settings/settings.json);
  baseBar = builtins.head baseSettings.barConfigs;
in
{
  andromeda.dms.settings = {
    # Match the 74 physical px notch scaled to 3476x2256 at scale = 2 (74 * 2256 / 1964 / 2 ≈ 42.5 -> 43 logical px).
    frameBarSize = 43;
    frameLauncherEmergeSide = "top";
    # BottomCenter (5) so volume/brightness OSD does not appear behind the notch.
    osdPosition = 5;
    # Base settings.json sets touchpadAccelSpeed = 1 (max libinput speed).
    # Use neutral 0.0 for apple-spi-trackpad.
    touchpadAccelSpeed = 0;
    barConfigs = [
      (
        baseBar
        // {
          position = 0; # top
          screenPreferences = [
            {
              name = "eDP-1";
              model = "Apple Panel";
            }
          ];
          leftWidgets = [
            {
              id = "launcherButton";
              enabled = true;
              launcherLogoMode = "os";
              launcherLogoColorOverride = "primary";
              launcherLogoSizeOffset = -7;
            }
            {
              id = "workspaceSwitcher";
              enabled = true;
              showWorkspaceApps = false;
              showOccupiedWorkspacesOnly = false;
              showWorkspaceIndex = true;
              showWorkspaceName = false;
            }
            "focusedWindow"
            {
              id = "music";
              enabled = true;
              overflowMode = "section";
              mediaSize = 1;
              mediaStyle = "controls";
            }
          ];
          # Leave center empty for the camera notch.
          centerWidgets = [ ];
          rightWidgets = [
            {
              id = "systemTray";
              enabled = true;
              trayUseInlineExpansion = false;
              overflowMode = "section";
            }
            "clipboard"
            {
              id = "dankKDEConnect";
              enabled = true;
            }
            "cpuUsage"
            "memUsage"
            "weather"
            "clock"
            "notificationButton"
            {
              id = "keyboard_layout_name";
              enabled = true;
            }
            {
              id = "controlCenterButton";
              enabled = true;
              showMicPercent = true;
              showAudioPercent = false;
              showBrightnessIcon = true;
              showBrightnessPercent = false;
              showBatteryIcon = true;
              showPrinterIcon = false;
              showIdleInhibitorIcon = false;
              showDoNotDisturbIcon = false;
            }
          ];
        }
      )
    ];
  };
}
