# Pi coding agent CLI with shared MCP server integration into mutable ~/.pi/agent/mcp.json.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  jsonFormat = pkgs.formats.json { };

  # Convert shared programs.mcp.servers entries to Pi's mcp.json schema.
  baseMcpServers = lib.mapAttrs (
    name: server:
    lib.hm.mcp.transformMcpServer {
      inherit server;
      extraTransforms = [
        (lib.hm.mcp.wrapEnvFilesCommand { inherit pkgs name; })
        lib.hm.mcp.addType
      ];
    }
  ) (lib.optionalAttrs config.programs.mcp.enable config.programs.mcp.servers);

  piMcpServers = lib.recursiveUpdate baseMcpServers config.andromedaAi.piMcpServers;

  mcpStatic = jsonFormat.generate "pi-mcp.json" {
    "$schema" = "https://pi.dev/schemas/mcp.schema.json";
    mcpServers = piMcpServers;
  };

  # Merge declarative MCP servers into ~/.pi/agent/mcp.json while keeping the file
  # writable for `pi mcp add/remove` and interactive `/mcp` adjustments.
  mergeMcpJson = lib.hm.generators.mkImpureConfigMerger {
    inherit pkgs;
    format = "json";
    empty = "{}";
    mode = "600";
    path = "${config.programs.pi-coding-agent.configDir}/mcp.json";
    staticSettings = mcpStatic;
    jqOperation = ''
      ($dynamic // {})
      | ."$schema" = $static."$schema"
      | .mcpServers = ((.mcpServers // {}) + $static.mcpServers)
    '';
  };
in
{
  options.andromedaAi.piMcpServers = lib.mkOption {
    type = lib.types.attrsOf jsonFormat.type;
    default = { };
    description = "Declarative Pi MCP server entries/overrides merged over programs.mcp.servers into ~/.pi/agent/mcp.json.";
  };

  config = lib.mkIf osConfig.andromeda.profiles.ai.enable {
    programs.pi-coding-agent = {
      enable = true;
      package = pkgs.pi-coding-agent;
      mutableSettings = true;
    };

    home.activation.piMcpConfig = lib.mkIf (piMcpServers != { }) (
      lib.hm.dag.entryAfter [ "linkGeneration" ] mergeMcpJson
    );
  };
}
