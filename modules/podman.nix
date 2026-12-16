# Podman container engine (rootless by default; NixOS auto-assigns subuid/subgid
# ranges for normal users). Provides a `docker` CLI compatibility shim.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.podman.enable {
  virtualisation = {
    podman = {
      enable = true;
      # Expose `docker` symlink, man pages, and shell completions backed by podman.
      dockerCompat = true;
      # Required for containers under compose to resolve each other by name.
      defaultNetwork.settings.dns_enabled = true;
    };
    oci-containers.backend = "podman";
  };
}
