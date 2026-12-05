# Solaar rewrites its config.yaml itself; it is only seeded when missing.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.solaar.enable {
  andromeda.seed.files.".config/solaar/config.yaml" = ./config.yaml;
}
