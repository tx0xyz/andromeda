# DMS applies its KDE colour scheme with plasma-apply-colorscheme, which its
# systemd service finds only in the system profile.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.desktop.enable {
  environment.systemPackages = [ pkgs.kdePackages.plasma-workspace ];

  # Must be in the session/systemd user environment, not only in login shells:
  # the DMS service starts quickshell from there and otherwise falls back to
  # gtk3, which breaks its qt6ct theming. The plugin comes from qt6ct-kde in
  # home/programs/theme.
  environment.sessionVariables.QT_QPA_PLATFORMTHEME = "qt6ct";
}
