{ pkgs, ... }:
let
  packages = pkgs.buildNpmPackage {
    pname = "pi-sandbox-extensions";
    version = "1.0.0";
    src = ./sandbox-packages;
    npmDepsHash = "sha256-3JfBcy/6qBgSymyHOuxYnpb++qXdlz6Te4XLfUNOIMI=";
    npmFlags = [ "--ignore-scripts" ];
    dontNpmBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -R node_modules "$out/"
      # Keep the existing lock/cache, but do not ship the sandbox extension.
      rm -r "$out/node_modules/@erichll/pi-sandbox"
      rm -rf "$out/node_modules/@anthropic-ai/sandbox-runtime"
      rm -f "$out/node_modules/.bin/srt"
      runHook postInstall
    '';
  };
in
{
  # Replace the old npm-installed permission/reviewer entries with pinned copies.
  programs.pi.coding-agent.settings.packages = map (name: "${packages}/node_modules/${name}") [
    "@gotgenes/pi-permission-system"
    "@erichll/pi-auto-review"
  ];

  home.file = {
    ".pi/agent/extensions/pi-permission-system/config.json".text = builtins.toJSON {
      authorizerChain = [ "pi-auto-review" ];
      permission = {
        "*" = "allow";
        path = {
          "*" = "allow";
          "*.env" = "deny";
          "*.env.*" = "deny";
          "*.env.example" = "allow";
          "*.pem" = "deny";
          "*.key" = "deny";
          "~/.ssh/*" = "deny";
          "~/.aws/*" = "deny";
        };
        # Send external-path requests to the authorizer before asking the user.
        external_directory = "ask";
        bash = {
          "*" = "ask";
          "sudo *" = "deny";
          "doas" = "deny";
          "doas *" = "deny";
          "*/doas" = "deny";
          "*/doas *" = "deny";
        };
      };
    };

    ".pi/agent/extensions/pi-auto-review/config.json".text = builtins.toJSON {
      model = "openai-codex/codex-auto-review";
      failureMode = "defer";
      timeoutMs = 90000;
    };
  };
}
