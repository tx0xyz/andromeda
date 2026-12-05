# NixOS host configurations exposed by the Andromeda flake.
{ inputs, ... }:
let
  mkHost =
    {
      name,
      system ? "x86_64-linux",
    }:
    let
      # Auto-import every .nix file under a directory (github:yunfachi/nypkgs).
      inherit (inputs.nypkgs.lib.${system}) umport;
    in
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs umport; };
      modules = [
        { nixpkgs.hostPlatform = inputs.nixpkgs.lib.mkDefault system; }
        ../hosts/${name}
      ];
    };
in
{
  flake.nixosConfigurations = {
    orion = mkHost { name = "orion"; };
  };
}
