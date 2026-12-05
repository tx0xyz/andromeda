# Neovim keymaps and which-key group labels.
let
  telescope = fn: "function() require('telescope.builtin').${fn}() end";
  nmap = key: action: desc: {
    mode = "n";
    inherit key action desc;
    silent = true;
  };
  nlua =
    key: action: desc:
    (nmap key action desc) // { lua = true; };
in
{
  programs.nvf.settings.vim = {
    keymaps = [
      (nmap "<Esc>" "<cmd>nohlsearch<CR>" "Clear search highlight")
      (nlua "<leader>q" "vim.diagnostic.setloclist" "Open diagnostic [Q]uickfix list")
      (nlua "<leader>d" "vim.diagnostic.open_float" "Open [d]iagnostic")
      {
        mode = "t";
        key = "<Esc><Esc>";
        action = "<C-\\><C-n>";
        desc = "Exit terminal mode";
      }

      (nlua "<leader>sh" (telescope "help_tags") "[S]earch [H]elp")
      (nlua "<leader>sk" (telescope "keymaps") "[S]earch [K]eymaps")
      (nlua "<leader>sf" (telescope "find_files") "[S]earch [F]iles")
      (nlua "<leader>ss" (telescope "builtin") "[S]earch [S]elect Telescope")
      (nlua "<leader>sw" (telescope "grep_string") "[S]earch current [W]ord")
      (nlua "<leader>sg" (telescope "live_grep") "[S]earch by [G]rep")
      (nlua "<leader>sd" (telescope "diagnostics") "[S]earch [D]iagnostics")
      (nlua "<leader>sr" (telescope "resume") "[S]earch [R]esume")
      (nlua "<leader>s." (telescope "oldfiles") "[S]earch Recent Files")
      (nlua "<leader><leader>" (telescope "buffers") "Find existing buffers")
      (nlua "<leader>/" ''
        function()
          require('telescope.builtin').current_buffer_fuzzy_find(
            require('telescope.themes').get_dropdown { winblend = 10, previewer = false })
        end
      '' "[/] Fuzzily search in current buffer")
      (nlua "<leader>s/" ''
        function()
          require('telescope.builtin').live_grep { grep_open_files = true, prompt_title = 'Live Grep in Open Files' }
        end
      '' "[S]earch [/] in Open Files")

      (nmap "\\" ":Neotree reveal<CR>" "NeoTree reveal")
      (nmap "<Tab>" "<Cmd>BufferLineCycleNext<CR>" "Next tab")
      (nmap "<leader>x" "<Cmd>bdelete<CR>" "Close buffer")

      (nmap "<C-h>" "<Cmd>TmuxNavigateLeft<CR>" "Tmux left")
      (nmap "<C-j>" "<Cmd>TmuxNavigateDown<CR>" "Tmux down")
      (nmap "<C-k>" "<Cmd>TmuxNavigateUp<CR>" "Tmux up")
      (nmap "<C-l>" "<Cmd>TmuxNavigateRight<CR>" "Tmux right")
    ];

    binds.whichKey = {
      enable = true;
      setupOpts.delay = 0;
      register = {
        "<leader>s" = "[S]earch";
        "<leader>t" = "[T]oggle";
        "<leader>h" = "Git [H]unk";
      };
    };
  };
}
