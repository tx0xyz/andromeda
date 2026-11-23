# Primary user, fish as login shell, doas instead of sudo.
{pkgs, ...}: {
  programs.fish.enable = true;

  users.users.nyxiz = {
    isNormalUser = true;
    uid = 1000;
    description = "nyxiz";
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input"
      "kvm"
    ];
    # Password hash lives outside the repo and the Nix store; it is created
    # by hand before first boot (see docs/secrets.md). If the file is absent
    # the account has no usable password.
    hashedPasswordFile = "/etc/secrets/nyxiz.passwd";
  };

  # doas replaces sudo. `persist` keeps the authentication for a few minutes.
  security.sudo.enable = false;
  security.doas = {
    enable = true;
    extraRules = [
      {
        groups = ["wheel"];
        keepEnv = true;
        noPass = true;
      }
    ];
  };

  # Compatibility wrapper so tools that call `sudo` (e.g. nixos-rebuild --sudo)
  # work through doas.
  environment.systemPackages = [pkgs.doas-sudo-shim];
}
