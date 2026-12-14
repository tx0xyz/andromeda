# Antigravity CLI, Antigravity App (antigravity-hub), declarative terminal
# sandbox permission rules, and native Material 3 theme seeds from matugen.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  jsonFormat = pkgs.formats.json { };

  # The terminal sandbox needs the NixOS loader and profile executables after pivot_root,
  # read-write access to the Nix daemon socket and Nix cache so `nix` works inside the sandbox,
  # plus command allow rules for routine NixOS/Git commands that need network or writable .git.
  sandboxPermissions = jsonFormat.generate "antigravity-sandbox-permissions.json" [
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

  # Map Material 3 tokens to Antigravity's jetbox_state_pb.CustomThemeSeeds schema.
  mkThemeSeeds = m3: {
    background = m3.background.hex;
    primary = m3.primary.hex;
    foregroundOverride = m3.on_background.hex;
    primaryForegroundOverride = m3.on_primary.hex;
    codeForegroundOverride = m3.tertiary.hex;
  };

  themeSettings = jsonFormat.generate "antigravity-theme-seeds.json" {
    userSettings = {
      customThemeSeedsLight = mkThemeSeeds osConfig.andromeda.theme.material.light;
      customThemeSeedsDark = mkThemeSeeds osConfig.andromeda.theme.material.dark;
    };
  };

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

  mergeThemeSeeds = lib.hm.generators.mkImpureConfigMerger {
    inherit pkgs;
    format = "json";
    empty = "{}";
    mode = "600";
    path = "${config.home.homeDirectory}/.gemini/config/config.json";
    staticSettings = themeSettings;
    # Replace customThemeSeedsLight/Dark wholesale while keeping every other
    # field in ~/.gemini/config/config.json (including themeMode and grants).
    jqOperation = "$dynamic | .userSettings = ((.userSettings // {}) + $static.userSettings)";
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.antigravity-cli = {
    enable = true;
    mutableSettings = true;
    enableMcpIntegration = true;
  };

  home.packages = lib.optionals osConfig.andromeda.profiles.desktop.enable [
    pkgs.antigravity-hub
  ];

  home.activation.antigravityConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    ${mergeSandboxPermissions "antigravity-cli/settings.json" [
      "permissions"
      "allow"
    ]}
    ${mergeSandboxPermissions "config/config.json" [
      "userSettings"
      "globalPermissionGrants"
      "allow"
    ]}
    ${lib.optionalString hasTheme mergeThemeSeeds}
  '';
}
