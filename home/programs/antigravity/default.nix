{
  config,
  lib,
  pkgs,
  ...
}:
let
  # The terminal sandbox needs the NixOS loader and profile executables after pivot_root,
  # read-write access to the Nix daemon socket and Nix cache so `nix` works inside the sandbox,
  # plus unsandboxed allow rules for routine NixOS/Git commands that need network or writable .git.
  sandboxPermissions = (pkgs.formats.json { }).generate "antigravity-sandbox-permissions.json" [
    "read_file(/nix/store/)"
    "read_file(/run/current-system/sw/)"
    "write_file(/nix/var/nix/daemon-socket/)"
    "write_file(${config.home.homeDirectory}/.cache/nix/)"
    "unsandboxed(nix eval)"
    "unsandboxed(nix search)"
    "unsandboxed(nix develop)"
    "unsandboxed(nix build)"
    "unsandboxed(nixos-option)"
    "unsandboxed(nixos-rebuild dry-build)"
    "unsandboxed(nh search)"
    "unsandboxed(nixfmt)"
    "unsandboxed(git status)"
    "unsandboxed(git diff)"
    "unsandboxed(git log)"
    "unsandboxed(git add)"
    "unsandboxed(git commit)"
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
        | ($dynamic | getpath($key) // []) as $existing
        | ($existing + ($static - $existing)) as $rules
        | $dynamic * (reduce ($key | reverse[]) as $part ($rules; {($part): .}))
      '';
    };
in
{
  programs.antigravity = {
    enable = true;
    package = pkgs.antigravity-ide.fhs;
  };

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
