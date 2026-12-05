# Stylix target overrides for Home Manager.
# GTK, Qt (qt6ct + Kvantum Base16), cursor, and fonts are managed by Stylix.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  stylix.targets = {
    # Hyprland uses a Lua config (home/programs/hyprland/colors.nix).
    hyprland.enable = false;
    # Profiles live in /vault/AppData; do not inject profile-specific CSS.
    zen-browser.enable = false;
    # Keep custom MangoHud overlay layout and colors.
    mangohud.enable = false;
  };
}
