# Hardware support for apollo (Apple MacBook Pro 14" M1 Pro, j314s / t6000)
# via NixOS Aurora (default + installed Stage 2 updater).
{
  inputs,
  ...
}:
{
  imports = [
    inputs.aurora.inputs.apple-silicon.nixosModules.default
    inputs.aurora.nixosModules.default
    inputs.aurora.nixosModules.installed
  ];

  nixpkgs.overlays = [
    inputs.aurora.inputs.apple-silicon.overlays.default
    inputs.aurora.overlays.default
  ];

  aurora = {
    # Andromeda provides Hyprland + DMS + dux-greeter.
    desktop = "minimal";

    # aurora-wifisync 0.4.4 writes key-mgmt=wpa-psk when importing macOS NVRAM
    # profiles, which breaks WPA3-only networks such as "catalyst" (key-mgmt=sae).
    wifisync.enable = false;

    fido.enable = true;

    update.flake = "/etc/nixos#apollo";
  };
}
