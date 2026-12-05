# Declarative KDE/KConfig settings without owning the whole file.
#
# Many KDE files (kdeglobals, dolphinrc, ...) are also rewritten by the apps or
# by DMS, so they cannot be read-only store symlinks. Instead every declared key
# is applied with kwriteconfig6 on activation; other keys are left untouched.
#
#   kconfig.<file>.<group>.<key> = value;   # file is relative to ~/.config
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kconfig;
  kwrite = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";

  render =
    v:
    if lib.isBool v then
      {
        type = "bool";
        value = lib.boolToString v;
      }
    else if lib.isInt v then
      {
        type = "int";
        value = toString v;
      }
    else
      {
        type = "string";
        value = toString v;
      };

  commands = lib.concatStringsSep "\n" (
    lib.concatLists (
      lib.mapAttrsToList (
        file: groups:
        lib.concatLists (
          lib.mapAttrsToList (
            group: keys:
            let
              groupFlags = lib.concatMapStringsSep " " (g: "--group ${lib.escapeShellArg g}") (
                lib.splitString "][" group
              );
            in
            lib.mapAttrsToList (
              key: value:
              let
                r = render value;
              in
              "run ${kwrite} --file ${lib.escapeShellArg file} ${groupFlags} --key ${lib.escapeShellArg key} --type ${r.type} ${lib.escapeShellArg r.value}"
            ) keys
          ) groups
        )
      ) cfg
    )
  );
in
{
  options.kconfig = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.attrsOf (
        lib.types.attrsOf (
          lib.types.oneOf [
            lib.types.bool
            lib.types.int
            lib.types.str
          ]
        )
      )
    );
    default = { };
    description = "KConfig keys to apply with kwriteconfig6, as file -> group -> key -> value.";
  };

  config = lib.mkIf (cfg != { }) {
    home.activation.kconfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      export XDG_CONFIG_HOME="''${XDG_CONFIG_HOME:-$HOME/.config}"
      ${commands}
    '';
  };
}
