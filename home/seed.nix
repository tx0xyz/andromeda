# One-shot seeding of writable user config files and directories.
# Copies files from the Nix store into $HOME only when the destination does not
# exist yet, leaving them writable for GUI applications afterwards.
{ config, lib, ... }:
let
  inherit (lib) mkOption types;
  cfg = config.andromeda.seed;
  hasSeeds = cfg.files != { } || cfg.dirs != { };

  fileCommands = lib.mapAttrsToList (
    relPath: src:
    let
      dst = "$HOME/${relPath}";
    in
    ''
      run mkdir -p "$(dirname "${dst}")"
      [ -e "${dst}" ] || run install -m 644 ${lib.escapeShellArg "${src}"} "${dst}"
    ''
  ) cfg.files;

  dirCommands = lib.mapAttrsToList (
    relDir: src:
    let
      dst = "$HOME/${relDir}";
    in
    ''
      run mkdir -p "${dst}"
      for f in ${lib.escapeShellArg "${src}"}/*; do
        [ -e "$f" ] || continue
        [ -e "${dst}/$(basename "$f")" ] || run install -m 644 "$f" "${dst}/"
      done
    ''
  ) cfg.dirs;
in
{
  options.andromeda.seed = {
    files = mkOption {
      type = types.attrsOf types.path;
      default = { };
      description = "Map of paths relative to $HOME to source files seeded once when missing.";
    };
    dirs = mkOption {
      type = types.attrsOf types.path;
      default = { };
      description = "Map of directories relative to $HOME to source directories whose files are seeded once when missing.";
    };
  };

  config = lib.mkIf hasSeeds {
    home.activation.andromedaSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] (
      lib.concatStringsSep "\n" (fileCommands ++ dirCommands)
    );
  };
}
