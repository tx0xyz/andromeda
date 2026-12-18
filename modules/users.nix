# Primary user, fish as login shell, doas instead of sudo.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  user = config.andromeda.user;
in
{
  programs.fish.enable = true;

  users.users.${user.name} = {
    isNormalUser = true;
    inherit (user) uid;
    description = user.name;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
    ];
  }
  // lib.optionalAttrs (user.hashedPasswordFile != null) {
    # Password hash lives outside the repo and the Nix store; it is created
    # by hand before first boot. If the file is absent the account has no
    # usable password.
    inherit (user) hashedPasswordFile;
  };

  # doas replaces sudo; wheel members authenticate with cached credentials and minimal env.
  security.sudo.enable = false;
  security.doas = {
    enable = true;
    extraRules = [
      {
        groups = [ "wheel" ];
        persist = true;
        setEnv = [ "TERMINFO" ];
      }
    ];
  };

  # Compatibility wrapper so tools that call `sudo` (e.g. nixos-rebuild --sudo)
  # work through doas.
  environment.systemPackages = [ pkgs.doas-sudo-shim ];
}
