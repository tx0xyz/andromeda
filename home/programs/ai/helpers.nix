# Shared Home Manager helpers for AI MCP wrappers and Antigravity plugins.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  jsonFormat = pkgs.formats.json { };
  vault = osConfig.andromeda.user.vault;

  # Build a strict KEY=VALUE env-loading wrapper around an MCP server package
  # without exposing the unwrapped binary on PATH or executing shell syntax.
  mkEnvMcpWrapper =
    {
      name,
      package,
      secretName,
      envFileVar,
      extraPackages ? [ ],
      requiredVars ? [ ],
      requiredAnyVars ? [ ],
      extraScript ? "",
    }:
    let
      envFile =
        if vault.enable then
          "${vault.path}/secrets/${secretName}.env"
        else
          "${config.xdg.configHome}/${secretName}-mcp/env";
    in
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [ package ] ++ extraPackages;
      text = ''
        load_env_file() {
          local env_file="$1"
          local line="" line_num=0 key="" val=""
          while IFS= read -r line || [[ -n "$line" ]]; do
            line_num=$((line_num + 1))
            line="''${line%$'\r'}"
            if [[ "$line" =~ ^[[:space:]]*(#.*)?$ ]]; then
              continue
            fi
            if [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
              key="''${BASH_REMATCH[1]}"
              val="''${BASH_REMATCH[2]}"
              if [[ "$val" =~ ^\"(.*)\"[[:space:]]*$ ]]; then
                val="''${BASH_REMATCH[1]}"
              elif [[ "$val" =~ ^\'(.*)\'[[:space:]]*$ ]]; then
                val="''${BASH_REMATCH[1]}"
              fi
              export "$key=$val"
            else
              printf '%s: invalid line %d in %s (expected KEY=VALUE)\n' "${name}" "$line_num" "$env_file" >&2
              return 1
            fi
          done < "$env_file"
        }

        env_file="''${${envFileVar}:-${envFile}}"
        if [[ -r "$env_file" ]]; then
          load_env_file "$env_file"
        fi
        ${extraScript}
        ${lib.concatMapStringsSep "\n" (var: ''
          if [[ -z "''${${var}:-}" ]]; then
            printf '%s: missing %s (set in environment or readable env file at %s)\n' "${name}" "${var}" "$env_file" >&2
            exit 1
          fi
        '') requiredVars}
        ${lib.optionalString (requiredAnyVars != [ ]) ''
          if ${lib.concatMapStringsSep " && " (var: ''[[ -z "''${${var}:-}" ]]'') requiredAnyVars}; then
            printf '%s: missing one of ${lib.concatStringsSep ", " requiredAnyVars} (set in environment or readable env file at %s)\n' "${name}" "$env_file" >&2
            exit 1
          fi
        ''}
        exec ${lib.getExe package} "$@"
      '';
    };

  # Generate home.file entries for an Antigravity Hub plugin under ~/.gemini/config/plugins/<name>.
  mkAntigravityPlugin =
    {
      name,
      displayName,
      description,
      command ? null,
      skillFile ? null,
      rulesFile ? null,
      disabled ? false,
      suggestedPrompts ? [ ],
    }:
    let
      manifest = {
        inherit name displayName description;
      }
      // lib.optionalAttrs disabled { inherit disabled; }
      // lib.optionalAttrs (suggestedPrompts != [ ]) { inherit suggestedPrompts; };

      pluginManifest = jsonFormat.generate "${name}-plugin.json" manifest;
      mcpConfig = jsonFormat.generate "${name}-mcp-config.json" {
        mcpServers.${name} = {
          inherit command;
        };
      };
    in
    {
      ".gemini/config/plugins/${name}/plugin.json".source = pluginManifest;
    }
    // lib.optionalAttrs (command != null) {
      ".gemini/config/plugins/${name}/mcp_config.json".source = mcpConfig;
    }
    // lib.optionalAttrs (rulesFile != null) {
      ".gemini/config/plugins/${name}/rules/AGENTS.md".source = rulesFile;
    }
    // lib.optionalAttrs (skillFile != null) {
      ".gemini/config/plugins/${name}/skills/${name}/SKILL.md".source = skillFile;
    };
in
{
  lib.andromedaAi = {
    inherit mkEnvMcpWrapper mkAntigravityPlugin;
  };
}
