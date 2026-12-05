# Neovim UI, navigation, git integration, and utility plugins.
{ lib, pkgs, ... }:
{
  programs.nvf.settings.vim = {
    telescope.enable = true;
    filetree.neo-tree.enable = true;
    statusline.lualine = {
      enable = true;
      setupOpts.options.theme = lib.mkForce "dms";
    };
    tabline.nvimBufferline.enable = true;

    git.gitsigns = {
      enable = true;
      mappings = {
        nextHunk = "]c";
        previousHunk = "[c";
        stageHunk = "<leader>hs";
        resetHunk = "<leader>hr";
        stageBuffer = "<leader>hS";
        undoStageHunk = "<leader>hu";
        resetBuffer = "<leader>hR";
        previewHunk = "<leader>hp";
        blameLine = "<leader>hb";
        diffThis = "<leader>hd";
        diffProject = "<leader>hD";
        toggleBlame = "<leader>tb";
        toggleDeleted = "<leader>tD";
      };
      setupOpts.signs = {
        add.text = "+";
        change.text = "~";
        delete.text = "_";
        topdelete.text = "‾";
        changedelete.text = "~";
      };
    };

    notes.todo-comments = {
      enable = true;
      setupOpts.signs = false;
    };
    mini = {
      ai = {
        enable = true;
        setupOpts.n_lines = 500;
      };
      surround.enable = true;
    };
    visuals = {
      nvim-web-devicons.enable = true;
      indent-blankline.enable = true;
      fidget-nvim.enable = true;
    };
    utility.guess-indent-nvim.enable = true;

    extraPlugins.vim-tmux-navigator.package = pkgs.vimPlugins.vim-tmux-navigator;
  };
}
