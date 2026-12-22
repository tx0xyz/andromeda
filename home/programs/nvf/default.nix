# Neovim through nvf (github:NotAShelf/nvf); replaces the lazy.nvim/kickstart
# config from Arch. LSP servers and formatters come from Nix, not Mason.
# Colors and statusline theme are managed by Stylix.
{
  inputs,
  lib,
  osConfig,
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

      # When embedded inside VS Code (asvetliakov.vscode-neovim), map our core
      # navigation/search keymaps to native VS Code actions.
      luaConfigRC.vscode = ''
        if vim.g.vscode then
          local vscode = require("vscode")
          local map = function(lhs, cmd, desc)
            vim.keymap.set("n", lhs, function() vscode.action(cmd) end, { silent = true, desc = desc })
          end
          map("<leader>sf", "workbench.action.quickOpen", "VS Code: Quick Open")
          map("<leader>sg", "workbench.action.findInFiles", "VS Code: Find in Files")
          map("<leader><leader>", "workbench.action.showAllEditors", "VS Code: Buffers")
          map("\\", "workbench.view.explorer", "VS Code: Explorer")
          map("<Tab>", "workbench.action.nextEditor", "VS Code: Next Editor")
          map("<leader>x", "workbench.action.closeActiveEditor", "VS Code: Close Editor")
          map("<leader>d", "editor.action.showHover", "VS Code: Hover")
          map("<C-h>", "workbench.action.navigateLeft", "VS Code: Navigate Left")
          map("<C-j>", "workbench.action.navigateDown", "VS Code: Navigate Down")
          map("<C-k>", "workbench.action.navigateUp", "VS Code: Navigate Up")
          map("<C-l>", "workbench.action.navigateRight", "VS Code: Navigate Right")
        end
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

  # xdg-open's generic launcher on Hyprland ignores Terminal=true; wrap nvim
  # in kitty -1 so text files open reliably from Dolphin, xdg-open, and portals.
  xdg.desktopEntries."org.neovim.nvim" = lib.mkIf osConfig.andromeda.profiles.desktop.enable {
    name = "Neovim";
    genericName = "Text Editor";
    comment = "Edit text files";
    exec = "kitty -1 -- nvim %F";
    icon = "nvim";
    terminal = false;
    categories = [
      "Utility"
      "TextEditor"
      "Development"
    ];
    mimeType = [
      "text/plain"
      "text/markdown"
      "text/x-makefile"
      "text/x-c"
      "text/x-c++"
      "text/x-shellscript"
      "application/x-shellscript"
      "application/json"
      "application/yaml"
      "application/toml"
      "application/xml"
      "application/x-zerosize"
    ];
  };
}
