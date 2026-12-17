return {
  {
    'nvim-treesitter/nvim-treesitter',
    ft = 'yaml',
    opts = function(_, opts)
      if type(opts.ensure_installed) == 'table' then
        vim.list_extend(opts.ensure_installed, { 'yaml' })
      end
    end,
  },
  {
    'b0o/schemastore.nvim',
    lazy = true,
  },
}
