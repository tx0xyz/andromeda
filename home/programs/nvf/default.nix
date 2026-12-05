# Neovim through nvf (github:NotAShelf/nvf); replaces the lazy.nvim/kickstart
# config from Arch. LSP servers and formatters come from Nix, not Mason.
{
  config,
  inputs,
  lib,
  pkgs,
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

      # Colors come from DMS: it writes ~/.config/nvim/colors/dms.lua and
      # lua/lualine/themes/dms.lua, which need the duxlabs-dev/base46 plugin.
      # nvf runs as NVIM_APPNAME=nvf, so DMS's ~/.config/nvim is added explicitly.
      additionalRuntimePaths = [ "${config.home.homeDirectory}/.config/nvim" ];

      luaConfigRC.theme = ''
        local ok = pcall(vim.cmd.colorscheme, "dms")
        if not ok then
          pcall(vim.cmd.colorscheme, "habamax")
        end
      '';

      autocmds = [
        {
          event = [ "TextYankPost" ];
          desc = "Highlight when yanking (copying) text";
          callback = mkLua "function() vim.hl.on_yank() end";
        }
      ];

      extraPlugins.base46.package = pkgs.vimUtils.buildVimPlugin {
        pname = "base46";
        version = "git";
        src = inputs.base46;
        # Integration modules require plugins that are not installed.
        doCheck = false;
        dontUseNvimRequireCheck = true;
      };
    };
  };

  programs.fish.shellAliases.v = "nvim";
  home.sessionVariables.MANPAGER = "nvim +Man!";
}
