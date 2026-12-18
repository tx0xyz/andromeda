# Host-specific DMS overrides for apollo (MacBook Pro 14", notch-aware top bar).
{
  andromeda.dms = {
    brightnessDevice = "backlight:apple-panel-bl";
    settings = {
      networkPreference = "wifi";
      # Match the 74 physical px notch scaled to 4032x2620 at scale = 2 (74 * 2620 / 1964 / 2 ≈ 49.4 -> 50 logical px).
      frameBarSize = 50;
      frameLauncherEmergeSide = "top";
      # BottomCenter (5) so volume/brightness OSD does not appear behind the notch.
      osdPosition = 5;
    };
    barOverrides = {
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
    };
  };
}
