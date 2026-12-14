return {
  {
    'catppuccin/nvim',
    priority = 1000, -- make sure to load this before all the other start plugins
    name = 'catppuccin',
    init = function()
      vim.cmd.colorscheme('catppuccin-latte')
    end,
    opts = {
      -- Explicit list avoids running `catppuccin.lib.detect_integrations` (which scans every plugin) on startup.
      auto_integrations = false,
      integrations = {
        blink_cmp = true,
        diffview = true,
        dropbar = { enabled = true, color_mode = true },
        gitsigns = true,
        hop = true,
        illuminate = true,
        mason = true,
        mini = true,
        nvim_surround = true,
        nvimtree = true,
        render_markdown = true,
        telescope = true,
        treesitter_context = true,
        which_key = true,
      },
      transparent_background = true,
      custom_highlights = {
        MiniTablineCurrent = { link = 'lualine_a_normal' },
        TabLineSel = { link = 'lualine_a_normal' }, -- MiniTablineCurrent default link to TabLineSel
        MiniTablineModifiedCurrent = { link = 'lualine_a_normal' },
        MiniTablineVisible = { link = 'lualine_a_inactive' },
        NonText = { fg = '#d20f3a' },
        GitSignsChangeLn = { link = 'GitSignsAddLn' },
        Folded = { bg = '#bcc0cc', italic = true }, -- latte surface1: make closed folds stand out
        -- tiny-cmdline links this to MsgArea, which is transparent here while FloatBorder has a bg,
        -- leaving a gray ring around a transparent body. Use the float bg for the whole window.
        TinyCmdlineNormal = { link = 'NormalFloat' },
      },
    },
  },
}
