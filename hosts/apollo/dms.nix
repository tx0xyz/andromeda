# Host-specific DMS overrides for apollo (MacBook Pro 14", notch-aware top bar).
{
  andromeda.dms = {
    brightnessDevice = "backlight:apple-panel-bl";
    settings = {
      networkPreference = "wifi";
      frameBarSize = 43;
      # Concentric with the MBP 14" top display corner (~37-38 phys px ≈ 25 logical px
      # at 4032x2620@2): frameRounding = 25 - frameThickness (8), window = 17 - gaps_out (4).
      frameRounding = 17;
      hyprlandLayoutRadiusOverride = 13;
      frameLauncherEmergeSide = "top";
      # BottomCenter (5) so volume/brightness OSD does not appear behind the notch.
      osdPosition = 5;
    };
    barOverrides = {
      position = 0; # top
      innerPadding = 3;
      fontScale = 1.05;
      widgetStyle = "segments";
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
