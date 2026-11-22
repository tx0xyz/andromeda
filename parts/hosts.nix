# NixOS configurations exposed by the flake.
{ inputs, ... }:
{
  flake.nixosConfigurations.orion = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ ../hosts/orion ];
  };
}
