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
  sandboxPermissionList = [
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

  permissionsStatic = jsonFormat.generate "antigravity-permissions.json" {
    allow = lib.unique config.andromedaAi.antigravityPermissions.allow;
    ask = lib.unique config.andromedaAi.antigravityPermissions.ask;
  };

  # Map Material 3 tokens to Antigravity's jetbox_state_pb.CustomThemeSeeds schema.
  mkThemeSeeds = m3: {
    background = m3.background.hex;
    primary = m3.primary.hex;
    foregroundOverride = m3.on_background.hex;
    primaryForegroundOverride = m3.on_primary.hex;
    codeForegroundOverride = m3.tertiary.hex;
  };

  configStatic = jsonFormat.generate "antigravity-config.json" (
    {
      permissions = {
        allow = lib.unique config.andromedaAi.antigravityPermissions.allow;
        ask = lib.unique config.andromedaAi.antigravityPermissions.ask;
      };
    }
    // lib.optionalAttrs hasTheme {
      userSettings = {
        customThemeSeedsLight = mkThemeSeeds osConfig.andromeda.theme.material.light;
        customThemeSeedsDark = mkThemeSeeds osConfig.andromeda.theme.material.dark;
      };
    }
  );

  emptyJson = jsonFormat.generate "antigravity-mcp-cleanup.json" { };

  mergeCliPermissions = lib.hm.generators.mkImpureConfigMerger {
    inherit pkgs;
    format = "json";
    empty = "{}";
    mode = "600";
    path = "${config.home.homeDirectory}/.gemini/antigravity-cli/settings.json";
    staticSettings = permissionsStatic;
    jqOperation = ''
      (($dynamic.permissions.allow // [])
        | map(select((type == "string" and (startswith("unsandboxed(") or startswith("mcp(outline_outline/"))) | not))) as $existingAllow
      | (($dynamic.permissions.ask // [])
        | map(select((type == "string" and (startswith("unsandboxed(") or startswith("mcp(outline_outline/"))) | not))) as $existingAsk
      | ($existingAllow + ($static.allow - $existingAllow)) as $allow
      | ($existingAsk + ($static.ask - $existingAsk)) as $ask
      | $dynamic
      | .permissions = ((.permissions // {}) + { allow: $allow, ask: $ask })
    '';
  };

  # Merge sandbox/MCP permission grants and conditional Material 3 theme seeds into
  # ~/.gemini/config/config.json in a single pass while preserving all user fields.
  mergeConfigJson = lib.hm.generators.mkImpureConfigMerger {
    inherit pkgs;
    format = "json";
    empty = "{}";
    mode = "600";
    path = "${config.home.homeDirectory}/.gemini/config/config.json";
    staticSettings = configStatic;
    jqOperation = ''
      (($dynamic.userSettings.globalPermissionGrants.allow // [])
        | map(select((type == "string" and (startswith("unsandboxed(") or startswith("mcp(outline_outline/"))) | not))) as $existingAllow
      | (($dynamic.userSettings.globalPermissionGrants.ask // [])
        | map(select((type == "string" and (startswith("unsandboxed(") or startswith("mcp(outline_outline/"))) | not))) as $existingAsk
      | ($existingAllow + ($static.permissions.allow - $existingAllow)) as $allow
      | ($existingAsk + ($static.permissions.ask - $existingAsk)) as $ask
      | $dynamic
      | .userSettings = ((.userSettings // {}) + ($static.userSettings // {}))
      | .userSettings.globalPermissionGrants = ((.userSettings.globalPermissionGrants // {}) + { allow: $allow, ask: $ask })
    '';
  };

  # Drop stale stdio keys from remote MCP servers left over by shallow merging.
  cleanRemoteMcpConfig = lib.hm.generators.mkImpureConfigMerger {
    inherit pkgs;
    format = "json";
    empty = "{}";
    mode = "600";
    path = "${config.home.homeDirectory}/.gemini/config/mcp_config.json";
    staticSettings = emptyJson;
    jqOperation = ''
      $dynamic
      | if (.mcpServers | type == "object") then
          .mcpServers |= with_entries(
            if (.value | type == "object" and has("serverUrl")) then
              .value |= del(.command, .args, .env)
            else
              .
            end
          )
        else
          .
        end
    '';
  };
in
{
  options.andromedaAi.antigravityPermissions = {
    allow = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Declarative Antigravity allow permission rules merged into CLI and App configs.";
    };
    ask = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Declarative Antigravity ask permission rules merged into CLI and App configs.";
    };
  };

  config = lib.mkIf osConfig.andromeda.profiles.ai.enable {
    andromedaAi.antigravityPermissions.allow = sandboxPermissionList;

    programs.antigravity-cli = {
      enable = true;
      mutableSettings = true;
      enableMcpIntegration = true;
    };

    home.packages = lib.optionals osConfig.andromeda.profiles.desktop.enable [
      pkgs.antigravity-hub
    ];

    home.activation.antigravityConfig =
      lib.hm.dag.entryAfter [ "linkGeneration" "antigravitySettings" ]
        ''
          ${mergeCliPermissions}
          ${mergeConfigJson}
          ${cleanRemoteMcpConfig}
        '';
  };
}
