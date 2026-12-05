# Host orion: host-specific hardware/storage + auto-imported shared modules.
{
  lib,
  umport,
  ...
}:
{
  imports = [
    # Host-specific (unique to this physical machine).
    ./hardware-configuration.nix
    ./hardware.nix
    ./storage.nix

    # Home-manager wiring and per-user config (home/).
    ../../home
  ]
  # Shared system policy: every .nix file under modules/ is imported.
  ++ umport { path = ../../modules; };

  networking.hostName = "orion";
  networking.domain = "lan";
  nixpkgs.hostPlatform = "x86_64-linux";
  # Allow only the unfree packages we use rather than opening up
  # nixpkgs.config.allowUnfree globally.
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "claude-code"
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
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = "26.11";
}
