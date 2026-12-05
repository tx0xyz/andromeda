# nh (nix helper), nom (nix-output-monitor) and nixfmt. nh picks nom up automatically
# for prettier build output.
{ pkgs, ... }:
{
  programs.nh = {
    enable = true;
    flake = "/etc/nixos"; # default flake for `nh os switch`
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 7d --keep 5";
    };
  };

  environment.systemPackages = [
    pkgs.nix-output-monitor
    pkgs.nixfmt
  ];
}
