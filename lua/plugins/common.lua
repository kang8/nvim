return {
  {
    'echasnovski/mini.basics',
    event = 'VeryLazy',
    config = function()
      require('mini.basics').setup({
        options = {
          extra_ui = true,
        },
        mappings = {
          basic = false,
        },
      })
      -- extra_ui makes floats and the popup menu 10% transparent. Their blank cells then show the
      -- text underneath in a faint color, which terminals with contrast correction (Rex, Ghostty)
      -- darken into readable stray characters.
      vim.o.winblend = 0
      vim.o.pumblend = 0
    end,
  },
  {
    'echasnovski/mini.pairs',
    event = 'VeryLazy',
    config = function()
      require('mini.pairs').setup({})
    end,
  },
  {
    'okuuva/auto-save.nvim',
    cmd = { '' }, -- prevent lazy.nvim from registering auto-save commands
    event = { 'InsertLeave', 'TextChanged' },
    opts = {
      debounce_delay = 500,
      condition = function(buf)
        if
          vim.tbl_contains({
            'gitcommit',
            'COMMIT_EDITMSG',
          }, vim.fn.getbufvar(buf, '&filetype'))
        then
          return false
        end
        return true
      end,
    },
  },
  {
    'kang8/smartim',
    event = 'VeryLazy',
    config = function()
      vim.g.smartim_default = 'com.apple.keylayout.ABC'
    end,
  },
  {
    'lambdalisue/suda.vim',
    cmd = {}, -- Unset 'suda.vim' command
    config = function()
      vim.cmd([[ cnoreabbrev sw w suda://% ]])
    end,
  },
  {
    'RRethy/vim-illuminate',
    event = 'BufReadPost',
    opts = {
      delay = 200,
      filetypes_denylist = {
        'NvimTree',
        'lazy',
        'dropbar_menu',
      },
    },
    config = function(_, opts)
      require('illuminate').configure(opts)
    end,
    -- stylua: ignore
    keys = {
      { ']]', function() require('illuminate').goto_next_reference(false) end, desc = 'Next Reference', },
      { '[[', function() require('illuminate').goto_prev_reference(false) end, desc = 'Prev Reference', },
    },
  },
  {
    'andymass/vim-matchup',
    cond = function()
      return not vim.g.vscode
    end,
    event = 'BufReadPost',
    config = function()
      vim.g.matchup_matchparen_offscreen = { method = 'popup' }
    end,
  },
  {
    'nacro90/numb.nvim',
    event = 'VeryLazy',
    config = true,
  },
  {
    'akinsho/toggleterm.nvim',
    event = 'BufReadPost',
    keys = {
      { '<Esc>', [[<C-\><C-n>]], mode = 't' },
      { '<D-j>', '<cmd>ToggleTerm direction=float<cr>', mode = { 'n', 't' } },
      {
        '<leader>lg',
        function()
          local lazygit = require('toggleterm.terminal').Terminal:new({
            cmd = 'lazygit --use-config-file=${HOME}/.config/lazygit/config.yml',
            hidden = true,
            direction = 'float',
            float_opts = {
              border = 'none',
            },
            on_open = function(_)
              vim.cmd('startinsert!')
            end,
            on_close = function(_) end,
            count = 99,
          })

          lazygit:toggle()
        end,
      },
    },
    config = true,
  },
  {
    'folke/todo-comments.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    opts = {
      signs = false, -- show icons in the signs column
    },
    -- stylua: ignore
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo comment" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous todo comment" },
    },
  },
  {
    'smoka7/hop.nvim',
    lazy = true,
    version = '*',
    event = { 'CursorHold', 'CursorHoldI' },
    keys = {
      { '<leader>w', '<cmd>HopWordMW<cr>', mode = { 'n', 'x' }, desc = 'jump: Goto word' },
      { '<leader>j', '<cmd>HopLineMW<cr>', mode = { 'n', 'x' }, desc = 'jump: Goto line' },
      { '<leader>k', '<cmd>HopLineMW<cr>', mode = { 'n', 'x' }, desc = 'jump: Goto line' },
      { '<leader>f', '<cmd>HopChar1MW<cr>', mode = { 'n', 'x' }, desc = 'jump: Goto one char' },
    },
    config = true,
  },
  {
    'Pocco81/true-zen.nvim',
    cmd = 'TZFocus',
    keys = {
      { '<leader>zf', '<cmd>TZFocus<CR>', mode = { 'n' }, desc = 'Toggle focus mode' },
    },
    config = true,
  },
  {
    'tzachar/highlight-undo.nvim',
    event = 'BufReadPost',
    -- match the native TextYankPost highlight set up in init below
    opts = {
      hlgroup = 'IncSearch',
      duration = 200,
    },
    init = function()
      -- Put/undo/redo highlights are handled by this plugin; yank does not
      -- modify the buffer so only a TextYankPost autocmd can cover it
      vim.api.nvim_create_autocmd('TextYankPost', {
        desc = 'Highlight yanked text',
        callback = function()
          vim.hl.hl_op({ timeout = 200 })
        end,
      })
    end,
  },
  {
    'yorickpeterse/nvim-window',
    keys = {
      {
        '<c-t>',
        function()
          require('nvim-window').pick()
        end,
        mode = { 'n' },
        desc = 'window: pick window',
      },
    },
    opts = {
      chars = { 'h', 'j', 'k', 'l', 'g', 's', 'a', 'd' },
    },
  },
  {
    'mrjones2014/smart-splits.nvim',
    lazy = false,
    dependencies = {
      { 'adriankarlen/smart-splits-backend-herdr', main = 'smart-splits-backend-herdr', opts = {} },
    },
    opts = {
      mux = { backend = 'smart-splits-backend-herdr' },
      move = {
        -- At the outer edge of herdr, carry on to the neighboring kitty window; in Rex, to the neighboring pane
        at_edge = function(ctx)
          if vim.env.HERDR_PANE_ID then
            vim.system({ vim.fn.expand('~/.config/herdr/kitty-neighbor.sh'), ctx.direction })
          elseif vim.env.REX_BLOCK then
            vim.system({ 'rex', 'focus', ctx.direction })
          end
        end,
      },
    },
    config = function(_, opts)
      require('smart-splits').setup(opts)

      -- stylua: ignore start
      vim.keymap.set('n', '<A-j>', require('smart-splits').move_cursor_down, { desc = 'window: Move cursor to the DOWN adjacent window' })
      vim.keymap.set('n', '<A-k>', require('smart-splits').move_cursor_up, { desc = 'window: Move cursor to the UP adjacent window' })
      vim.keymap.set('n', '<A-l>', require('smart-splits').move_cursor_right, { desc = 'window: Move cursor to the RIGHT adjacent window' })
      vim.keymap.set('n', '<A-h>', require('smart-splits').move_cursor_left, { desc = 'window: Move cursor to the LEFT adjacent window' })
      vim.keymap.set('n', '<C-A-j>', require('smart-splits').resize_down, { desc = 'window: Resize current window DOWN' })
      vim.keymap.set('n', '<C-A-k>', require('smart-splits').resize_up, { desc = 'window: Resize current window UP' })
      vim.keymap.set('n', '<C-A-h>', require('smart-splits').resize_left, { desc = 'window: Resize current window LEFT' })
      vim.keymap.set('n', '<C-A-l>', require('smart-splits').resize_right, { desc = 'window: Resize current window RIGHT' })
      -- stylua: ignore end
    end,
  },
  {
    'm4xshen/hardtime.nvim',
    dependencies = { 'MunifTanjim/nui.nvim', 'nvim-lua/plenary.nvim' },
    opts = {
      disable_mouse = false,
      max_count = 10,
      hints = {
        ['[dcyvV][ia][%(%)]'] = {
          message = function(keys)
            return 'Use ' .. keys:sub(1, 2) .. 'b instead of ' .. keys
          end,
          length = 3,
        },
      },
      restricted_keys = {
        ['j'] = {},
        ['k'] = {},
        ['l'] = {},
      },
    },
  },
  {
    'NStefan002/visual-surround.nvim',
    config = true,
  },
  {
    'junegunn/vim-easy-align',
    event = 'VeryLazy',
    config = function()
      -- don't use keys property, because is will lazy do
      vim.keymap.set({ 'n', 'x' }, 'ga', '<Plug>(EasyAlign)')
    end,
  },
  {
    'cbochs/portal.nvim',
    keys = {
      { '<leader>i', '<cmd>Portal jumplist forward<cr>', desc = 'Portal: Jump Forward' },
      { '<leader>o', '<cmd>Portal jumplist backward<cr>', desc = 'Portal: Jump Backward' },
    },
  },
  {
    'chrisgrieser/nvim-spider',
    keys = {
      { 'w', "<cmd>lua require('spider').motion('w')<CR>", mode = { 'n', 'o', 'x' } },
      { 'e', "<cmd>lua require('spider').motion('e')<CR>", mode = { 'n', 'o', 'x' } },
      { 'b', "<cmd>lua require('spider').motion('b')<CR>", mode = { 'n', 'o', 'x' } },
    },
  },
  {
    'kylechui/nvim-surround',
    event = 'VeryLazy',
    opts = true,
  },
  {
    'chrisgrieser/nvim-origami',
    event = 'VeryLazy',
    opts = {},
    init = function()
      vim.o.statuscolumn =
        '%=%l%#FoldColumn#%{foldlevel(v:lnum) > foldlevel(v:lnum - 1) ? (foldclosed(v:lnum) == -1 ? "▾" : "▸") : " " }%*'

      vim.opt.foldlevel = 99
      vim.opt.foldlevelstart = 99
    end,
  },
  {
    'lewis6991/hover.nvim',
    opts = {
      providers = {
        'hover.providers.diagnostic',
        'hover.providers.dap',
        'hover.providers.lsp',
        'hover.providers.gh',
        'hover.providers.gh_user',
        'hover.providers.dictionary',
        'hover.providers.man',
      },
    },
    keys = {
      {
        'K',
        function()
          require('hover').open()
        end,
        desc = 'hover.nvim (open)',
      },
      {
        'gK',
        function()
          require('hover').enter()
        end,
        desc = 'hover.nvim (enter)',
      },
      {
        '<MouseMove>',
        function()
          require('hover').mouse()
        end,
        desc = 'hover.nvim (mouse)',
      },
    },
  },
  {
    'dmtrKovalenko/fff.nvim',
    build = function()
      require('fff.download').download_or_build_binary()
    end,
    -- https://github.com/dmtrKovalenko/fff.nvim?tab=readme-ov-file#configuration
    opts = {
      debug = {
        enabled = true,
        show_scores = true,
      },
      layout = {
        -- prompt_position = 'top',
        -- preview_position = 'top',
      },
    },
    lazy = false,
    keys = {
      {
        '<D-p>',
        function()
          require('fff').find_files()
        end,
        desc = 'FFFind files',
      },
    },
  },
}
