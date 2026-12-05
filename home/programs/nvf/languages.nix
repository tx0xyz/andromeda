# Neovim LSP, diagnostics, languages, treesitter, formatting, and completion.
{ pkgs, ... }:
{
  programs.nvf.settings.vim = {
    diagnostics = {
      enable = true;
      config = {
        severity_sort = true;
        float = {
          border = "rounded";
          source = "if_many";
        };
        virtual_text = {
          source = "if_many";
          spacing = 2;
        };
      };
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      inlayHints.enable = true;
      presets.nixd.enable = false;
    };

    languages = {
      enableTreesitter = true;
      enableFormat = true;
      enableExtraDiagnostics = true;

      go.enable = true;
      python = {
        enable = true;
        format.type = [ "ruff" ];
        lsp = {
          enable = true;
          servers = [ "ruff" ];
        };
      };
      typescript.enable = true;
      lua.enable = true;
      java.enable = true;
      json.enable = true;
      bash.enable = true;
      clang.enable = true;
      html.enable = true;
      markdown.enable = true;
      nix.enable = true;
    };

    treesitter = {
      enable = true;
      highlight.enable = true;
      indent.enable = true;
      grammars = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
        diff
        vim
        vimdoc
        luadoc
        query
        hyprlang
      ];
    };

    formatter.conform-nvim = {
      enable = true;
      setupOpts.notify_on_error = false;
    };

    autocomplete.blink-cmp = {
      enable = true;
      setupOpts = {
        completion.documentation = {
          auto_show = false;
          auto_show_delay_ms = 500;
        };
        signature.enabled = true;
      };
    };
    snippets.luasnip.enable = true;
  };
}
