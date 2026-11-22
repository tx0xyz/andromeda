# DMS applies its KDE colour scheme with plasma-apply-colorscheme, which its
# systemd service finds only in the system profile.
{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.kdePackages.plasma-workspace ];
}
