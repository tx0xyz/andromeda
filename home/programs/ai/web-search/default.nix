# Declarative Pi web search (SearXNG) and Markdown page fetch extension.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  piConfigDir = config.programs.pi-coding-agent.configDir;

  defaultEnvFile =
    if vault.enable then
      "${vault.path}/secrets/searxng.env"
    else
      "${config.xdg.configHome}/searxng/env";

  pythonWithTrafilatura = pkgs.python3.withPackages (ps: [ ps.trafilatura ]);

  fetchMarkdown = pkgs.writeShellApplication {
    name = "pi-web-fetch-markdown";
    text = ''
      exec ${pythonWithTrafilatura}/bin/python3 ${./fetch-markdown.py} "$@"
    '';
  };

  extensionFile = pkgs.replaceVars ./extension.ts {
    fetchMarkdownBin = lib.getExe fetchMarkdown;
    inherit defaultEnvFile;
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  home.file = {
    "${piConfigDir}/extensions/web-search.ts".source = extensionFile;
    "${piConfigDir}/skills/web-search/SKILL.md".source = ./SKILL.md;
  };
}
