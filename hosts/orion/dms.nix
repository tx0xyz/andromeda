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
  };
}
