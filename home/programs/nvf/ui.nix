# Neovim UI, navigation, git integration, and utility plugins.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
in
{
  programs.nvf.settings.vim = {
    theme = lib.mkIf hasTheme {
      enable = true;
      name = "base16";
      base16-colors = {
        inherit (config.lib.stylix.colors.withHashtag)
          base00
          base01
          base02
          base03
          base04
          base05
          base06
          base07
          base08
          base09
          base0A
          base0B
          base0C
          base0D
          base0E
          base0F
          ;
      };
    };

    # nvf's base16 theme ignores vim.theme.transparent; clear background groups
    # so Neovim inside kitty inherits native terminal transparency.
    luaConfigRC.transparentBackground = lib.mkIf osConfig.andromeda.theme.transparency.enable ''
      if not vim.g.vscode then
        local function clear_bg()
          for _, group in ipairs({
            "Normal",
            "NormalNC",
            "SignColumn",
            "EndOfBuffer",
            "NeoTreeNormal",
            "NeoTreeNormalNC",
            "NeoTreeEndOfBuffer",
          }) do
            vim.api.nvim_set_hl(0, group, { bg = "none" })
          end
        end
        clear_bg()
        vim.api.nvim_create_autocmd("ColorScheme", { callback = clear_bg })
      end
    '';

    telescope.enable = true;
    filetree.neo-tree.enable = true;
    statusline.lualine = {
      enable = true;
      setupOpts.options.theme = lib.mkIf hasTheme "base16";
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
  };
}
