# Outline Wiki & long-term agent memory via Outline's native Streamable HTTP MCP endpoint.
{
  lib,
  osConfig,
  config,
  pkgs,
  ...
}:
let
  ai = config.lib.andromedaAi;
  outlineMcpUrl = "https://docs.nyxiz.xyz/mcp";
  piConfigDir = config.programs.pi-coding-agent.configDir;

  autoTools = [
    "list_collections"
    "list_documents"
    "list_collection_documents"
    "fetch"
    "list_comments"
    "get_document_changes"
    "list_templates"
    "list_users"
    "list_notifications"
    "create_document"
    "update_document"
    "create_comment"
    "update_comment"
    "create_attachment"
    "restore_document"
  ];

  askTools = [
    "delete_document"
    "move_document"
    "create_collection"
    "update_collection"
    "delete_collection"
    "delete_comment"
    "update_notifications"
  ];

  codexToolApprovals =
    lib.genAttrs autoTools (_: {
      approval_mode = "approve";
    })
    // lib.genAttrs askTools (_: {
      approval_mode = "prompt";
    });

  piAskToolsJson = builtins.toJSON (map (tool: "mcp__outline__${tool}") askTools);

  # Pi executes MCP tools without prompting by default; gate destructive Outline
  # actions via a user extension matching Antigravity's `ask` and Codex's `prompt`.
  piOutlinePermissionsExtension = pkgs.writeText "pi-outline-permissions.ts" ''
    import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

    const ASK_TOOLS = new Set<string>(${piAskToolsJson});

    export default function (pi: ExtensionAPI) {
      pi.on("tool_call", async (event, ctx) => {
        if (!ASK_TOOLS.has(event.toolName)) return undefined;

        const action = event.toolName.replace(/^mcp__outline__/, "");
        if (!ctx.hasUI) {
          return {
            block: true,
            reason: `Outline tool "''${action}" requires user confirmation (no UI available)`,
          };
        }

        const args = JSON.stringify(event.input ?? {}, null, 2);
        const confirmed = await ctx.ui.confirm(
          `Confirm Outline: ''${action}`,
          `Allow ''${event.toolName}?\n\n''${args}`,
        );

        if (!confirmed) {
          return { block: true, reason: `User declined Outline tool "''${action}"` };
        }

        return undefined;
      });
    }
  '';
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.mcp = {
    enable = true;
    servers.outline = {
      url = outlineMcpUrl;
    };
  };

  programs.antigravity-cli.mcpServers.outline.tools = {
    list_collections.eager = true;
    list_collection_documents.eager = true;
    list_documents.eager = true;
    fetch.eager = true;
  };

  andromedaAi.antigravityPermissions = {
    allow = map (tool: "mcp(outline/${tool})") autoTools;
    ask = map (tool: "mcp(outline/${tool})") askTools;
  };

  andromedaAi.piMcpServers.outline = {
    description = "Outline wiki and long-term agent memory (docs.nyxiz.xyz).";
    exposure = "deferred";
    toolExposure = {
      list_collections = "direct";
      list_collection_documents = "direct";
      list_documents = "direct";
      fetch = "direct";
    };
  };

  home.file =
    ai.mkAntigravityPlugin {
      name = "outline";
      displayName = "Outline Memory & Wiki";
      description = "Long-term agent memory and compounding LLM Wiki workflow for Outline (docs.nyxiz.xyz).";
      rulesFile = ./AGENTS.md;
      skillFile = ./SKILL.md;
      suggestedPrompts = [
        "Bootstrap the dedicated `wiki` collection in Outline with LLM Wiki structure"
        "Ingest this source into my Outline `wiki` collection and update related pages"
        "Query my Outline `wiki` collection and propose filing durable synthesis back"
        "Run a lint health-check on my Outline `wiki` collection"
        "Recall what we know in Outline about my infrastructure or preferences"
      ];
    }
    // {
      "${piConfigDir}/skills/outline/SKILL.md".source = ./SKILL.md;
      "${piConfigDir}/extensions/outline-permissions.ts".source = piOutlinePermissionsExtension;
      "${piConfigDir}/prompts/wiki-init.md".source = ./prompts/wiki-init.md;
      "${piConfigDir}/prompts/wiki-ingest.md".source = ./prompts/wiki-ingest.md;
      "${piConfigDir}/prompts/wiki-query.md".source = ./prompts/wiki-query.md;
      "${piConfigDir}/prompts/wiki-lint.md".source = ./prompts/wiki-lint.md;
    };

  programs.pi-coding-agent.context = builtins.readFile ./AGENTS.md;

  programs.codex = {
    context = builtins.readFile ./AGENTS.md;
    skills.outline = ./SKILL.md;
    # Repeat `url` because Home Manager merges `settings.mcp_servers` shallowly over `programs.mcp.servers`.
    settings.mcp_servers.outline = {
      url = outlineMcpUrl;
      default_tools_approval_mode = "prompt";
      tools = codexToolApprovals;
    };
  };
}
