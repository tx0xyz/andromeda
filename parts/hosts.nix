# NixOS configurations exposed by the flake.
{ inputs, ... }:
let
  system = "x86_64-linux";
  # Auto-import every .nix file under a directory (github:yunfachi/nypkgs).
  inherit (inputs.nypkgs.lib.${system}) umport;
in
{
  flake.nixosConfigurations.orion = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs umport; };
    modules = [ ../hosts/orion ];
  };
}
