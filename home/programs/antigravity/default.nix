{
  config,
  lib,
  pkgs,
  ...
}:
let
  # The terminal sandbox needs the NixOS loader and profile executables after pivot_root.
  sandboxReads = (pkgs.formats.json { }).generate "antigravity-sandbox-reads.json" [
    "read_file(/nix/store/)"
    "read_file(/run/current-system/sw/)"
  ];

  mergeSandboxReads =
    file: keyPath:
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      mode = "600";
      path = "${config.home.homeDirectory}/.gemini/${file}";
      staticSettings = sandboxReads;
      jqOperation = ''
        ${builtins.toJSON keyPath} as $key
        | ($dynamic | getpath($key) // []) as $existing
        | ($existing + ($static - $existing)) as $rules
        | $dynamic * (reduce ($key | reverse[]) as $part ($rules; {($part): .}))
      '';
    };
in
{
  programs.antigravity-cli.enable = true;

  programs.antigravity = {
    enable = true;
    package = pkgs.antigravity-ide.fhs;
  };

  home.activation.antigravitySandboxReads = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    ${mergeSandboxReads "antigravity-cli/settings.json" [
      "permissions"
      "allow"
    ]}
    ${mergeSandboxReads "config/config.json" [
      "userSettings"
      "globalPermissionGrants"
      "allow"
    ]}
  '';
}
