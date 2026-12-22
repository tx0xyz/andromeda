# home-manager wiring (NixOS module, no separate `home-manager switch`).
# Every .nix file in this directory (except this one) is a home-manager
# module for the primary Andromeda user, auto-imported with umport.
{
  config,
  inputs,
  lib,
  umport,
  ...
}:
let
  stateVersion = config.system.stateVersion;
  user = config.andromeda.user.name;
  profiles = config.andromeda.profiles;
in
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  andromeda.unfreePackages =
    lib.optionals profiles.ai.enable [
      "antigravity-cli"
    ]
    ++ lib.optionals (profiles.ai.enable && profiles.desktop.enable) [
      "antigravity-acp"
      "antigravity-hub"
    ]
    ++ lib.optionals profiles.desktop.enable [
      "code"
      "intellij-idea"
      "rider"
      "vscode"
      "vscode-extension-MS-python-vscode-pylance"
      "vscode-extension-ms-vscode-remote-remote-containers"
      "vscode-extension-ms-vscode-remote-remote-ssh"
    ];

  # Rider 2026.2.4 is marked insecure in nixpkgs (CVE-2026-111497, CVE-2026-114938 / nixpkgs#590447).
  nixpkgs.config.permittedInsecurePackages = lib.optionals profiles.desktop.enable [
    "rider-2026.2.4"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = { inherit inputs; };
    users.${user} = {
      imports = umport {
        path = ./.;
        exclude = [
          ./default.nix
          ./programs/dms/settings.nix
        ];
      };
      home.stateVersion = stateVersion;
    };
  };
}
