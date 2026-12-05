# Antigravity CLI, Antigravity App (antigravity-hub), and declarative terminal sandbox permission rules.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # The terminal sandbox needs the NixOS loader and profile executables after pivot_root,
  # read-write access to the Nix daemon socket and Nix cache so `nix` works inside the sandbox,
  # plus command allow rules for routine NixOS/Git commands that need network or writable .git.
  sandboxPermissions = (pkgs.formats.json { }).generate "antigravity-sandbox-permissions.json" [
    "read_file(/nix/store/)"
    "read_file(/run/current-system/sw/)"
    "write_file(/nix/var/nix/daemon-socket/)"
    "write_file(${config.home.homeDirectory}/.cache/nix/)"
    "command(nix eval)"
    "command(nix search)"
    "command(nix develop)"
    "command(nix build)"
    "command(nixos-option)"
    "command(nixos-rebuild dry-build)"
    "command(nh search)"
    "command(nixfmt)"
    "command(git status)"
    "command(git diff)"
    "command(git log)"
    "command(git add)"
    "command(git commit)"
  ];

  mergeSandboxPermissions =
    file: keyPath:
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      mode = "600";
      path = "${config.home.homeDirectory}/.gemini/${file}";
      staticSettings = sandboxPermissions;
      jqOperation = ''
        ${builtins.toJSON keyPath} as $key
        | (($dynamic | getpath($key) // []) | map(select((type == "string" and startswith("unsandboxed(")) | not))) as $existing
        | ($existing + ($static - $existing)) as $rules
        | $dynamic * (reduce ($key | reverse[]) as $part ($rules; {($part): .}))
      '';
    };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.antigravity-cli.enable = true;

  home.packages = lib.optionals osConfig.andromeda.profiles.desktop.enable [
    pkgs.antigravity-hub
  ];

  home.activation.antigravitySandboxReads = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    ${mergeSandboxPermissions "antigravity-cli/settings.json" [
      "permissions"
      "allow"
    ]}
    ${mergeSandboxPermissions "config/config.json" [
      "userSettings"
      "globalPermissionGrants"
      "allow"
    ]}
  '';
}
