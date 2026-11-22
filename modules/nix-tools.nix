# nh (nix helper) and nom (nix-output-monitor). nh picks nom up automatically
# for prettier build output.
{ pkgs, ... }:
{
  programs.nh = {
    enable = true;
    flake = "/etc/nixos"; # default flake for `nh os switch`
  };

  environment.systemPackages = [ pkgs.nix-output-monitor ];
}
