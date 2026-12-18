# Host-specific DMS overrides for apollo (MacBook Pro 14", notch-aware top bar).
{
  andromeda.dms = {
    brightnessDevice = "backlight:apple-panel-bl";
    settings = {
      networkPreference = "wifi";
      frameEnabled = false;
      hyprlandLayoutGapsOverride = 8;
      hyprlandLayoutGapsOutOverride = 8;
      # Concentric with the MBP 14" top display corner (~37-38 phys px ≈ 25 logical px
      # at 4032x2620@2) with no frame border: 25 - gaps_out (8) = 17.
      hyprlandLayoutRadiusOverride = 17;
      # BottomCenter (5) so volume/brightness OSD does not appear behind the notch.
      osdPosition = 5;
    };
    barOverrides = {
      position = 0; # top
      spacing = 0;
      squareCorners = true;
      innerPadding = 7;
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
          id = "battery";
          enabled = true;
          showBatteryPercent = true;
          batteryStyle = "icon";
        }
        {
          id = "controlCenterButton";
          enabled = true;
          showMicPercent = true;
          showAudioPercent = false;
          showBrightnessIcon = true;
          showBrightnessPercent = false;
          showBatteryIcon = false;
          showPrinterIcon = false;
          showIdleInhibitorIcon = false;
          showDoNotDisturbIcon = false;
        }
      ];
    };
    # Fractional _synced coordinates for 2016x1310 logical with top-center notch.
    lockScreenPositions = {
      lock_status._synced = {
        anchorX = "end";
        anchorY = "start";
        x = 0.015;
        y = 0.02;
      };
      lock_clock._synced = {
        anchorX = "center";
        anchorY = "start";
        x = 0.0;
        y = 0.08;
      };
      lock_notifications._synced = {
        anchorX = "center";
        anchorY = "end";
        x = 0.0;
        y = 0.15;
      };
      lock_auth._synced = {
        anchorX = "center";
        anchorY = "end";
        x = 0.0;
        y = 0.07;
      };
      greeter_session._synced = {
        anchorX = "start";
        anchorY = "end";
        x = 0.015;
        y = 0.02;
      };
    };
  };
}
