# Syncthing continuous file synchronization running as the primary user.
# Keys, device/folder config, and index live out-of-store in
# ~/.local/state/syncthing (migrated from Arch) so secrets and device IDs stay
# out of the repo and remain editable via the Web UI.
{ config, lib, ... }:
let
  user = config.andromeda.user;
  userHome = config.users.users.${user.name}.home;
  stateDir = "${userHome}/.local/state/syncthing";
in
lib.mkIf config.andromeda.profiles.syncthing.enable {
  services.syncthing = {
    enable = true;
    user = user.name;
    group = "users";
    dataDir = userHome;
    configDir = stateDir;
    databaseDir = stateDir;
    openDefaultPorts = true;
    # Keep config.xml authoritative so migrated devices/folders and Web UI edits
    # are preserved if `settings` is ever configured later.
    overrideDevices = false;
    overrideFolders = false;
  };

  systemd.services.syncthing.unitConfig.RequiresMountsFor = lib.concatStringsSep " " (
    [ stateDir ] ++ lib.optionals user.vault.enable [ user.vault.path ]
  );
}
