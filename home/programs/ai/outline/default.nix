# Outline Wiki & long-term agent memory via Outline's native Streamable HTTP MCP endpoint.
{
  lib,
  osConfig,
  config,
  ...
}:
let
  ai = config.lib.andromedaAi;
  outlineMcpUrl = "https://docs.nyxiz.xyz/mcp";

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
    list_documents.eager = true;
    fetch.eager = true;
  };

  andromedaAi.antigravityPermissions = {
    allow = map (tool: "mcp(outline/${tool})") autoTools;
    ask = map (tool: "mcp(outline/${tool})") askTools;
  };

  home.file = ai.mkAntigravityPlugin {
    name = "outline";
    displayName = "Outline Memory & Wiki";
    description = "Long-term agent memory and knowledge base workflow for Outline (docs.nyxiz.xyz).";
    rulesFile = ./AGENTS.md;
    skillFile = ./SKILL.md;
    suggestedPrompts = [
      "Recall what we know in Outline about my infrastructure or preferences"
      "List my Outline collections and recent memory notes"
      "Save key decisions and lessons from this session to Outline"
    ];
  };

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
