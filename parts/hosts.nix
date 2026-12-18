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
        ../hosts/common.nix
        ../hosts/${name}
        ../home
      ]
      # Shared system policy: every .nix file under modules/ is imported.
      ++ umport { path = ../modules; };
    };
in
{
  flake.nixosConfigurations = {
    orion = mkHost { name = "orion"; };
    apollo = mkHost {
      name = "apollo";
      system = "aarch64-linux";
    };
  };
}
