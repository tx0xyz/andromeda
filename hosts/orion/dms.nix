# Host-specific DMS overrides for orion (dual desktop monitors, ethernet, DDC).
{
  andromeda.dms = {
    brightnessDevice = "ddc:i2c-10";
    settings = {
      networkPreference = "ethernet";
      mouseAccelSpeed = -0.5;
    };
    barOverrides.screenPreferences = [
      {
        name = "DP-3";
        model = "AI27AXC";
      }
      {
        name = "DP-2";
        model = "Mi Monitor";
      }
    ];
    # Fractional _synced coordinates across Orion's 2560x1440 logical displays.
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
        y = 0.1;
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
