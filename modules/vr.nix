# VR: WiVRn (OpenXR streaming to a standalone headset) with xrizer as the
# OpenVR -> OpenXR translation layer, so SteamVR games run through WiVRn.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.vr.enable {
  services.wivrn = {
    enable = true;
    openFirewall = true;
    # Started with the user session (it was wanted by default.target on Arch).
    autoStart = true;
    # Asynchronous reprojection.
    highPriority = true;
    # Expose the WiVRn OpenXR runtime to Steam's pressure-vessel containers.
    steam.importOXRRuntimes = true;

    config = {
      enable = true;
      json = {
        debug-gui = false;
        hid-forwarding = false;
        lh-stick-deadzone = 0.0;
        use-steamvr-lh = true;
        # OpenVR <-> OpenXR translator (/opt/xrizer on Arch).
        openvr-compat-path = "${pkgs.xrizer}/lib/xrizer";
      };
    };
  };

  # Make WiVRn the active OpenXR runtime for every OpenXR application (the
  # dashboard can also do this per user in ~/.config/openxr).
  environment.etc."xdg/openxr/1/active_runtime.json".source =
    "${config.services.wivrn.package}/share/openxr/1/openxr_wivrn.json";
}
