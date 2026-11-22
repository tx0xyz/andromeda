# home-manager, wired into every host via NixOS modules (no separate
# `home-manager switch` step). Per-host program/dotfile config belongs in
# later increments; this just establishes the (mandatory) integration.
{ inputs, config, pkgs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    users.nyxiz = {
      home.stateVersion = config.system.stateVersion;
      home.packages = [
        pkgs.claude-code
        pkgs.codex
      ];
      programs.fish.enable = true;
      programs.git.enable = true;
    };
  };
}
