# DMS user config. Everything is declared in Nix except the Hyprland Lua files
# DMS rewrites itself (binds, colors, layout, outputs, ...): they are only
# seeded from ./hypr when missing and stay writable.
{ lib, ... }:
{
  xdg.configFile."dms/settings.json".source = ./settings.json;

  home.activation.dmsHyprSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dir="$HOME/.config/hypr/dms"
    run mkdir -p "$dir"
    for f in ${./hypr}/*.lua; do
      [ -e "$dir/$(basename "$f")" ] || run install -m 644 "$f" "$dir/"
    done
  '';
}
