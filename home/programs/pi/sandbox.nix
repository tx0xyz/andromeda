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
      runHook postInstall
    '';
  };
in
{
  home.packages = with pkgs; [
    bubblewrap
    socat
    ripgrep
    nodejs
  ];

  # Replace the old npm-installed permission/reviewer entries with pinned copies.
  programs.pi.coding-agent.settings.packages = map (name: "${packages}/node_modules/${name}") [
    "@gotgenes/pi-permission-system"
    "@erichll/pi-auto-review"
    "@erichll/pi-sandbox"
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
        external_directory = "deny";
        bash = {
          "*" = "allow";
          "sudo *" = "deny";
          "doas" = "deny";
          "doas *" = "deny";
          "*/doas" = "deny";
          "*/doas *" = "deny";
        };
      };
    };

    ".pi/agent/extensions/pi-sandbox/config.json".text = builtins.toJSON {
      subagents.provider = "builtin";
      hostIPC = {
        mode = "ask";
        preflightCommandPrefixes = [ "docker compose ps" ];
        retryOnUnixSocketError = false;
      };
      filesystem.additionalAllowRead = [ ];
    };

    ".pi/agent/extensions/pi-auto-review/config.json".text = builtins.toJSON {
      model = "codex-auto-review";
      failureMode = "defer";
      timeoutMs = 90000;
    };
  };
}
