# Shared DMS settings (host-specific overrides live in hosts/<host>/dms.nix).
{
  "lockScreenWidgetInstances" = [
    {
      "id" = "lock_clock";
      "widgetType" = "desktopClock";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "style" = "expressive";
        "transparency" = 0;
        "weight" = 0;
        "twoTone" = true;
        "showDate" = false;
        "showDigitalSeconds" = false;
        "showAnalogNumbers" = false;
        "showAnalogSeconds" = true;
        "autoPosition" = false;
        "colorMode" = "default";
        "customColor" = "#ffffff";
        "fontFamily" = "Notable";
      };
    }
    {
      "id" = "lock_date";
      "widgetType" = "lockDate";
      "enabled" = false;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "format" = "short";
        "colorMode" = "default";
        "customColor" = "#ffffff";
      };
    }
    {
      "id" = "lock_auth";
      "widgetType" = "lockAuth";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "style" = "expressive";
        "profileVisibility" = "never";
        "passwordVisibility" = "always";
      };
    }
    {
      "id" = "lock_notifications";
      "widgetType" = "lockNotifications";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "mode" = 1;
      };
    }
    {
      "id" = "lock_status";
      "widgetType" = "lockStatus";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "showMediaPlayer" = false;
        "showWeather" = true;
        "background" = false;
      };
    }
    {
      "id" = "lock_power";
      "widgetType" = "lockPower";
      "enabled" = false;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "shape" = "round";
      };
    }
  ];
  "greeterWidgetInstances" = [
    {
      "id" = "lock_clock";
      "widgetType" = "desktopClock";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "style" = "expressive";
        "transparency" = 0;
        "weight" = 0;
        "twoTone" = true;
        "showDate" = false;
        "showDigitalSeconds" = false;
        "showAnalogNumbers" = false;
        "showAnalogSeconds" = true;
        "autoPosition" = false;
        "colorMode" = "default";
        "customColor" = "#ffffff";
        "fontFamily" = "Notable";
      };
    }
    {
      "id" = "lock_date";
      "widgetType" = "lockDate";
      "enabled" = false;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "format" = "short";
        "colorMode" = "default";
        "customColor" = "#ffffff";
      };
    }
    {
      "id" = "lock_auth";
      "widgetType" = "lockAuth";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "style" = "expressive";
        "profileVisibility" = "never";
        "passwordVisibility" = "always";
      };
    }
    {
      "id" = "lock_status";
      "widgetType" = "lockStatus";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "showMediaPlayer" = false;
        "showWeather" = true;
        "background" = false;
      };
    }
    {
      "id" = "lock_power";
      "widgetType" = "lockPower";
      "enabled" = false;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
        "shape" = "round";
      };
    }
    {
      "id" = "greeter_session";
      "widgetType" = "greeterSession";
      "enabled" = true;
      "config" = {
        "displayPreferences" = [ "all" ];
        "syncPositionAcrossScreens" = true;
      };
      "name" = "Session";
    }
  ];
  "displayNameMode" = "model";
  "currentThemeName" = "dynamic";
  "animationDuration" = 400;
  "blurBorderEnabled" = true;
  "wallpaperBackgroundColorMode" = "primary";
  "textRenderQuality" = 4;
  "powerMenuActions" = [
    "reboot"
    "logout"
    "poweroff"
    "lock"
    "suspend"
    "hibernate"
  ];
  "powerMenuGridLayout" = true;
  "dockConfigs" = [
    {
      "id" = "dock";
      "name" = "Dock";
      "enabled" = false;
      "screenPreferences" = [ "all" ];
      "showOnLastDisplay" = true;
      "position" = 2;
      "mode" = "compact";
      "middleClickAction" = "close";
      "taskbarAlign" = "center";
      "widgetExpansion" = "popout";
      "iconSize" = 40;
      "spacing" = 4;
      "itemSpacing" = 4;
      "margin" = 0;
      "bottomGap" = 0;
      "transparency" = 1;
      "followInterfaceStyle" = true;
      "autoHide" = false;
      "smartAutoHide" = false;
      "useOverlayLayer" = false;
      "editOnRightClick" = false;
      "showOnFullscreen" = false;
      "openOnOverview" = false;
      "groupByApp" = false;
      "separatePinnedAndRunningApps" = false;
      "restoreSpecialWorkspaceOnClick" = false;
      "isolateDisplays" = false;
      "indicatorStyle" = "circle";
      "borderEnabled" = false;
      "borderColor" = "surfaceText";
      "borderOpacity" = 1;
      "borderThickness" = 1;
      "launcherEnabled" = false;
      "launcherLogoMode" = "apps";
      "launcherLogoCustomPath" = "";
      "launcherLogoColorOverride" = "";
      "launcherLogoSizeOffset" = 0;
      "launcherLogoBrightness" = 0.5;
      "launcherLogoContrast" = 1;
      "maxVisibleApps" = 0;
      "maxVisibleRunningApps" = 0;
      "showOverflowBadge" = true;
      "showTrash" = false;
      "trashFileManager" = "default";
      "trashCustomCommand" = "";
      "magnification" = false;
      "magnificationScale" = 130;
      "magnificationProfile" = "parabolic";
      "magnificationExpand" = false;
      "order" = [ ];
      "widgets" = [
        {
          "id" = "dock_launcher";
          "widgetId" = "dockLauncher";
          "enabled" = true;
        }
        {
          "id" = "dock_apps";
          "widgetId" = "appsDock";
          "enabled" = true;
        }
        {
          "id" = "dock_trash";
          "widgetId" = "dockTrash";
          "enabled" = true;
        }
      ];
    }
  ];
  "currentThemeCategory" = "dynamic";
  "popupTransparency" = 0.5;
  "windSpeedUnit" = "ms";
  "springBounce" = 0;
  "blurEnabled" = true;
  "blurBorderSeeded" = true;
  "foregroundLayerTransparency" = 0.35;
  "controlCenterWidgets" = [
    {
      "id" = "user";
      "enabled" = true;
      "w" = 3;
      "h" = 1;
      "col" = 0;
      "row" = 0;
      "hostname" = true;
      "compositor" = false;
      "badge" = false;
    }
    {
      "id" = "settings";
      "enabled" = true;
      "w" = 1;
      "h" = 1;
      "small" = false;
      "col" = 7;
      "row" = 1;
    }
    {
      "id" = "lock";
      "enabled" = true;
      "w" = 1;
      "h" = 1;
      "small" = false;
      "col" = 7;
      "row" = 3;
    }
    {
      "id" = "power";
      "enabled" = true;
      "w" = 1;
      "h" = 1;
      "small" = false;
      "col" = 7;
      "row" = 0;
    }
    {
      "id" = "volumeSlider";
      "enabled" = true;
      "w" = 1;
      "h" = 4;
      "col" = 1;
      "row" = 1;
    }
    {
      "id" = "inputVolumeSlider";
      "enabled" = true;
      "w" = 1;
      "h" = 4;
      "col" = 2;
      "row" = 1;
    }
    {
      "id" = "wifi";
      "enabled" = true;
      "w" = 3;
      "h" = 1;
      "col" = 3;
      "row" = 0;
    }
    {
      "id" = "bluetooth";
      "enabled" = true;
      "w" = 4;
      "h" = 1;
      "col" = 3;
      "row" = 1;
    }
    {
      "id" = "darkMode";
      "enabled" = true;
      "w" = 1;
      "h" = 1;
      "col" = 7;
      "row" = 2;
      "small" = false;
    }
    {
      "id" = "brightnessSlider";
      "enabled" = true;
      "w" = 1;
      "h" = 4;
      "instanceId" = "muuv2bct12d9thyt71fbw5kuqx37qt";
      "col" = 0;
      "row" = 1;
    }
    {
      "id" = "audioOutput";
      "enabled" = true;
      "w" = 4;
      "h" = 1;
      "col" = 3;
      "row" = 2;
      "small" = false;
    }
    {
      "id" = "audioInput";
      "enabled" = true;
      "w" = 4;
      "h" = 1;
      "col" = 3;
      "row" = 3;
      "small" = false;
    }
    {
      "id" = "builtin_vpn";
      "enabled" = true;
      "w" = 1;
      "h" = 1;
      "col" = 6;
      "row" = 0;
    }
    {
      "id" = "edit";
      "enabled" = true;
      "w" = 1;
      "h" = 1;
      "small" = false;
      "col" = 7;
      "row" = 4;
    }
    {
      "id" = "idleInhibitor";
      "enabled" = true;
      "w" = 4;
      "h" = 1;
    }
    {
      "id" = "runningApps";
      "enabled" = true;
      "w" = 8;
      "h" = 1;
      "col" = 0;
      "row" = 5;
      "small" = false;
    }
  ];
  "appIdSubstitutions" = [ ];
  "spotlightSectionViewModes" = {
    "apps" = "list";
  };
  "dashCards" = [
    {
      "id" = "clock";
      "w" = 2;
      "h" = 1;
      "col" = 0;
      "row" = 0;
    }
    {
      "id" = "weather";
      "w" = 1;
      "h" = 1;
      "col" = 2;
      "row" = 0;
    }
    {
      "id" = "calendar";
      "w" = 3;
      "h" = 3;
      "col" = 3;
      "row" = 1;
    }
    {
      "id" = "media";
      "w" = 3;
      "h" = 3;
      "col" = 0;
      "row" = 1;
    }
    {
      "id" = "disk";
      "w" = 1;
      "h" = 1;
      "col" = 3;
      "row" = 0;
    }
    {
      "id" = "memory";
      "w" = 1;
      "h" = 1;
      "col" = 4;
      "row" = 0;
    }
    {
      "id" = "cpu";
      "w" = 1;
      "h" = 1;
      "col" = 5;
      "row" = 0;
    }
  ];
  "dashOptions" = {
    "media" = {
      "animatedArt" = true;
    };
    "overview" = {
      "panelRows" = 4;
    };
  };
  "networkPreference" = "auto";
  "iconThemeDark" = "breeze-dark";
  "iconThemeLight" = "breeze";
  "cursorSettings" = {
    "theme" = "Bibata-Modern-Classic";
    "size" = 24;
    "niri" = {
      "hideWhenTyping" = false;
      "hideAfterInactiveMs" = 0;
    };
    "hyprland" = {
      "hideOnKeyPress" = false;
      "hideOnTouch" = false;
      "inactiveTimeout" = 0;
    };
    "mango" = {
      "cursorHideTimeout" = 0;
    };
  };
  "acLockTimeout" = 900;
  "acSuspendTimeout" = 1800;
  "acSuspendBehavior" = 2;
  "acPostLockMonitorTimeout" = 15;
  "lockBeforeSuspend" = true;
  "terminalsAlwaysDark" = true;
  "matugenTemplateNeovim" = false;
  "enableU2f" = true;
  "greeterEnableU2f" = false;
  "u2fMode" = "and";
  "lockScreenSecurityKeyShortcutEnabled" = true;
  "notificationPopupPosition" = 3;
  "osdPosition" = 4;
  "osdPowerProfileEnabled" = true;
  "updaterCheckOnStart" = false;
  "connectedFrameBarStyleBackups" = {
    "default" = {
      "shadowIntensity" = 0;
      "squareCorners" = false;
      "attachToScreenEdge" = false;
      "gothCornersEnabled" = false;
      "borderEnabled" = false;
    };
  };
  "barConfigs" = [
    {
      "id" = "default";
      "name" = "Main Bar";
      "enabled" = true;
      "position" = 1;
      "screenPreferences" = [ "all" ];
      "showOnLastDisplay" = true;
      "leftWidgets" = [
        {
          "id" = "launcherButton";
          "enabled" = true;
          "launcherLogoMode" = "os";
          "launcherLogoColorOverride" = "primary";
          "launcherLogoSizeOffset" = -7;
        }
        {
          "id" = "workspaceSwitcher";
          "enabled" = true;
          "showWorkspaceApps" = false;
          "showOccupiedWorkspacesOnly" = false;
          "showWorkspaceIndex" = true;
          "showWorkspaceName" = false;
        }
        "focusedWindow"
      ];
      "centerWidgets" = [
        {
          "id" = "music";
          "enabled" = true;
          "overflowMode" = "section";
          "mediaSize" = 2;
          "mediaStyle" = "controls";
        }
        "clock"
        "weather"
      ];
      "rightWidgets" = [
        {
          "id" = "systemTray";
          "enabled" = true;
          "trayUseInlineExpansion" = false;
          "overflowMode" = "section";
        }
        "clipboard"
        {
          "id" = "dankKDEConnect";
          "enabled" = true;
        }
        "cpuUsage"
        "memUsage"
        "notificationButton"
        {
          "id" = "keyboard_layout_name";
          "enabled" = true;
        }
        {
          "id" = "controlCenterButton";
          "enabled" = true;
          "showMicPercent" = true;
          "showAudioPercent" = false;
          "showBrightnessIcon" = false;
          "showBrightnessPercent" = false;
          "showBatteryIcon" = false;
          "showPrinterIcon" = false;
          "showIdleInhibitorIcon" = false;
          "showDoNotDisturbIcon" = false;
        }
      ];
      "spacing" = 4;
      "innerPadding" = 2;
      "barInsetPadding" = -1;
      "barLengthPadding" = 0;
      "bottomGap" = 0;
      "attachToScreenEdge" = false;
      "transparency" = 0.5;
      "widgetTransparency" = 1;
      "squareCorners" = false;
      "noBackground" = false;
      "maximizeWidgetIcons" = false;
      "maximizeWidgetText" = false;
      "widgetPadding" = 8;
      "batteryColorMode" = "theme";
      "gothCornersEnabled" = false;
      "gothCornerRadiusOverride" = false;
      "gothCornerRadiusValue" = 12;
      "borderEnabled" = false;
      "borderColor" = "surfaceText";
      "borderOpacity" = 1;
      "borderThickness" = 1;
      "widgetOutlineEnabled" = false;
      "widgetOutlineColor" = "primary";
      "widgetOutlineOpacity" = 1;
      "widgetOutlineThickness" = 1;
      "fontScale" = 1;
      "iconScale" = 1;
      "autoHide" = false;
      "autoHideStrict" = false;
      "autoHideDelay" = 250;
      "showOnWindowsOpen" = false;
      "openOnOverview" = false;
      "visible" = true;
      "popupGapsAuto" = true;
      "popupGapsManual" = 4;
      "maximizeDetection" = true;
      "useOverlayLayer" = false;
      "scrollEnabled" = true;
      "scrollXBehavior" = "focusWindow";
      "scrollYBehavior" = "workspace";
      "shadowIntensity" = 0;
      "shadowOpacity" = 60;
      "shadowColorMode" = "default";
      "shadowCustomColor" = "#000000";
      "clickThrough" = false;
      "hoverPopouts" = false;
      "hoverPopoutDelay" = 150;
      "followInterfaceStyle" = false;
      "widgetFollowInterfaceStyle" = true;
      "dot" = false;
      "islandRouteLauncher" = "island";
      "islandRouteControlCenter" = "follow";
      "islandHomeLayout" = [
        {
          "id" = "media";
          "enabled" = true;
        }
        {
          "id" = "clock";
          "enabled" = true;
        }
        {
          "id" = "notifications";
          "enabled" = true;
        }
        {
          "id" = "privacy";
          "enabled" = true;
        }
        {
          "id" = "weather";
          "enabled" = true;
        }
        {
          "id" = "status";
          "enabled" = false;
        }
        {
          "id" = "volume";
          "enabled" = false;
        }
        {
          "id" = "brightness";
          "enabled" = false;
        }
      ];
      "islandInteractionMode" = "hybrid";
      "islandUseOverlayLayer" = false;
    }
  ];
  "builtInPluginSettings" = {
    "dms_settings_search" = {
      "trigger" = "?";
    };
    "dms_clipboard_search" = {
      "trigger" = "cb";
    };
    "dms_power" = {
      "trigger" = "pw";
    };
    "dms_qr_generator" = {
      "trigger" = "qrg";
    };
  };
  "frameEnabled" = true;
  "frameThickness" = 8;
  "frameScreenPreferences" = [ "all" ];
  "configVersion" = 42;
  "bluetoothMprisEnabled" = true;
  "frameCloseGaps" = true;
  "frameBarSize" = 40;
  "frameMode" = "connected";
  "frameLauncherEmergeSide" = "bottom";
  "desktopWidgetInstances" = [ ];
  "blurLayerOutlineOpacity" = 0;
  "focusRingWidth" = 1.5;
  "focusRingEnabled" = true;
  "dashTabs" = [
    {
      "id" = "overview";
      "enabled" = true;
    }
    {
      "id" = "media";
      "enabled" = true;
    }
    {
      "id" = "wallpaper";
      "enabled" = true;
    }
    {
      "id" = "weather";
      "enabled" = true;
    }
    {
      "id" = "wellbeing";
      "enabled" = true;
    }
    {
      "id" = "notifications";
      "enabled" = false;
    }
    {
      "id" = "settings";
      "enabled" = false;
    }
  ];
  "notificationDndWhileScreenSharing" = false;
  "mouseAccelSpeed" = 0;
  "touchpadAccelSpeed" = 0;
  "touchpadAccelProfile" = "default";
}
