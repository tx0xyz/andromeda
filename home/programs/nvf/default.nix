# Neovim through nvf (github:NotAShelf/nvf); replaces the lazy.nvim/kickstart
# config from Arch. LSP servers and formatters come from Nix, not Mason.
# Colors and statusline theme are managed by Stylix.
{
  inputs,
  lib,
  ...
}:
let
  mkLua = lib.generators.mkLuaInline;
in
{
  imports = [ inputs.nvf.homeModules.default ];

  programs.nvf = {
    enable = true;
    defaultEditor = true;

    settings.vim = {
      viAlias = false;
      vimAlias = false;

      globals = {
        mapleader = " ";
        maplocalleader = " ";
        have_nerd_font = true;
      };

      options = {
        tabstop = 2;
        shiftwidth = 2;
        expandtab = true;
        mouse = "a";
        showmode = false;
        breakindent = true;
        ignorecase = true;
        smartcase = true;
        signcolumn = "yes";
        updatetime = 250;
        timeoutlen = 300;
        splitright = true;
        splitbelow = true;
        list = true;
        inccommand = "split";
        cursorline = true;
        scrolloff = 10;
        confirm = true;
      };

      lineNumberMode = "relNumber";
      undoFile.enable = true;
      clipboard = {
        enable = true;
        registers = "unnamedplus";
      };

      luaConfigRC.listchars = ''
        vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
      '';

      autocmds = [
        {
          event = [ "TextYankPost" ];
          desc = "Highlight when yanking (copying) text";
          callback = mkLua "function() vim.hl.on_yank() end";
        }
      ];
    };
  };

  programs.fish.shellAliases.v = "nvim";
  home.sessionVariables.MANPAGER = "nvim +Man!";
}
