# Shared Firejail helper for Wayland desktop apps with filtered session D-Bus.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  apps = config.andromeda.firejail.apps;

  defaultDbusTalk = [
    "org.freedesktop.Notifications"
    "org.freedesktop.secrets"
    "org.kde.StatusNotifierWatcher"
    "org.freedesktop.portal.*"
  ];

  mkProfile =
    name: app:
    pkgs.writeText "${name}.profile" (
      lib.concatStringsSep "\n" (
        lib.optional (app.preLines != "") app.preLines
        ++ [ "include ${pkgs.firejail}/etc/firejail/${app.baseProfile}" ]
        ++ lib.optional (app.postLines != "") app.postLines
        ++ [
          "env NIXOS_OZONE_WL=1"
          "dbus-user filter"
        ]
        ++ map (bus: "dbus-user.own ${bus}") app.dbusOwn
        ++ map (bus: "dbus-user.talk ${bus}") (defaultDbusTalk ++ app.extraDbusTalk)
        ++ [ "dbus-system none" ]
      )
      + "\n"
    );
in
{
  options.andromeda.firejail.apps = mkOption {
    default = { };
    description = "Wayland desktop apps wrapped with Firejail and filtered session D-Bus.";
    type = types.attrsOf (
      types.submodule {
        options = {
          package = mkOption {
            type = types.package;
            description = "Package providing the unwrapped binary and desktop files.";
          };
          baseProfile = mkOption {
            type = types.str;
            description = "Stock profile filename under pkgs.firejail/etc/firejail/.";
          };
          preLines = mkOption {
            type = types.lines;
            default = "";
            description = "Extra Firejail profile lines placed before the stock include.";
          };
          postLines = mkOption {
            type = types.lines;
            default = "";
            description = "Extra Firejail profile lines placed after the stock include.";
          };
          dbusOwn = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "Session D-Bus names the app is allowed to own.";
          };
          extraDbusTalk = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "Additional session D-Bus names the app is allowed to talk to.";
          };
          binaries = mkOption {
            type = types.attrsOf (
              types.submodule {
                options = {
                  executable = mkOption { type = types.str; };
                  desktop = mkOption { type = types.str; };
                };
              }
            );
            description = "Wrapped binaries registered in programs.firejail.wrappedBinaries.";
          };
        };
      }
    );
  };

  config = lib.mkIf (apps != { }) {
    environment.systemPackages = lib.mapAttrsToList (_: app: app.package) apps;

    programs.firejail = {
      enable = true;
      wrappedBinaries = lib.mkMerge (
        lib.mapAttrsToList (
          name: app:
          let
            profile = mkProfile name app;
          in
          lib.mapAttrs (_: bin: bin // { inherit profile; }) app.binaries
        ) apps
      );
    };
  };
}
