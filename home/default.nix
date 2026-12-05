# home-manager wiring (NixOS module, no separate `home-manager switch`).
# Every .nix file in this directory (except this one) is a home-manager
# module for nyxiz, auto-imported with umport: one file per concern/program.
# To disable a program, delete its file or add it to `exclude`.
{
  inputs,
  config,
  umport,
  ...
}:
let
  stateVersion = config.system.stateVersion;
in
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = { inherit inputs; };
    users.nyxiz = {
      imports = umport {
        path = ./.;
        exclude = [ ./default.nix ];
      };
      home.stateVersion = stateVersion;
    };
  };
}
