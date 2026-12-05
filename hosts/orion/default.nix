# Host orion: host-specific hardware/storage, Andromeda profiles, and shared modules.
{ umport, ... }:
{
  imports = [
    # Host-specific (unique to this physical machine).
    ./hardware-configuration.nix
    ./hardware.nix
    ./monitors.nix
    ./storage.nix

    # Home-manager wiring and per-user config (home/).
    ../../home
  ]
  # Shared system policy: every .nix file under modules/ is imported.
  ++ umport { path = ../../modules; };

  networking.hostName = "orion";
  networking.domain = "lan";
  nixpkgs.hostPlatform = "x86_64-linux";

  andromeda = {
    user = {
      name = "nyxiz";
      uid = 1000;
      hashedPasswordFile = "/etc/secrets/nyxiz.passwd";
      authorizedKeys = [
        # priv-infra
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFRkzEj6ookNFrjGAh0ExzaLZ8P5V3PKkqJNnyfmjhVn tx0@apollo"
      ];
      vault.enable = true;
    };

    boot = {
      secureBoot.enable = true;
      zenKernel.enable = true;
      tmpfs.enable = true;
      plymouth.enable = true;
    };

    profiles = {
      desktop.enable = true;
      gaming.enable = true;
      vr.enable = true;
      ai.enable = true;
      docker.enable = true;
      lsw.enable = true;
      android.enable = true;
      bluetooth.enable = true;
      solaar.enable = true;
      u2f.enable = true;
    };

    # Distributed to individual modules in Commit 2/3.
    unfreePackages = [
      "steam"
      "steam-unwrapped"
      "steam-original"
      "steam-run"
      "spotify"
      "google-chrome"
      "chatgpt"
      "chatgpt-primary-runtime"
      "vscode"
      "code"
      "android-studio"
      "antigravity-acp"
      "antigravity-cli"
    ];
  };

  system.stateVersion = "26.11";
}
