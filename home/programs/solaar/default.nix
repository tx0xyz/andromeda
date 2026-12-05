# Solaar rewrites its config.yaml itself; it is only seeded when missing.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.solaar.enable {
  home.activation.solaarSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="$HOME/.config/solaar"
    run mkdir -p "$dst"
    [ -e "$dst/config.yaml" ] || run install -m 644 ${./config.yaml} "$dst/config.yaml"
  '';
}
