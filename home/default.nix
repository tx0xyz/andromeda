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
    lib.optionals profiles.desktop.enable [
      "vscode"
      "code"
      "vscode-extension-MS-python-vscode-pylance"
      "vscode-extension-ms-vscode-remote-remote-ssh"
      "vscode-extension-ms-vscode-remote-remote-containers"
    ]
    ++ lib.optionals profiles.ai.enable [
      "antigravity-acp"
      "antigravity-cli"
      "antigravity-hub"
    ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = { inherit inputs; };
    users.${user} = {
      imports = umport {
        path = ./.;
        exclude = [ ./default.nix ];
      };
      home.stateVersion = stateVersion;
    };
  };
}
