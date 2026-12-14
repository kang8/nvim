local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  -- stylua: ignore
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  spec = {
    { import = 'plugins' },
    { import = 'plugins.lang' },
  },
  defaults = {
    version = false, -- always use the latest git commit
  },
  install = { colorscheme = { 'catppuccin' } },
  change_detection = {
    enabled = false,
  },
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        'dir', -- nvim 0.13 directory browser; nvim-tree handles directories
        'gzip',
        'matchit', -- replaced by vim-matchup
        'matchparen', -- replaced by vim-matchup
        'netrwPlugin',
        'rplugin',
        'spellfile',
        'tarPlugin',
        'tohtml',
        'tutor',
        'zip', -- nvim 0.13 renamed zipPlugin.vim to zip.lua
      },
    },
  },
})
