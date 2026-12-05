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

      autocmds = [
        {
          event = [ "TextYankPost" ];
          desc = "Highlight when yanking (copying) text";
          callback = mkLua "function() vim.hl.on_yank() end";
        }
      ];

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

      telescope.enable = true;
      filetree.neo-tree.enable = true;
      statusline.lualine = {
        enable = true;
        setupOpts.options.theme = lib.mkForce "dms";
      };
      tabline.nvimBufferline.enable = true;
      binds.whichKey = {
        enable = true;
        setupOpts.delay = 0;
        register = {
          "<leader>s" = "[S]earch";
          "<leader>t" = "[T]oggle";
          "<leader>h" = "Git [H]unk";
        };
      };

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

      extraPlugins = {
        vim-tmux-navigator.package = pkgs.vimPlugins.vim-tmux-navigator;
        base46.package = pkgs.vimUtils.buildVimPlugin {
          pname = "base46";
          version = "git";
          src = inputs.base46;
          # Integration modules require plugins that are not installed.
          doCheck = false;
          dontUseNvimRequireCheck = true;
        };
      };
    };
  };

  programs.fish.shellAliases.v = "nvim";
  home.sessionVariables.MANPAGER = "nvim +Man!";
}
