-- Prepend Mason's bin dir to PATH so LSP servers work even while mason.nvim is lazy-loaded.
local mason_bin = vim.fn.stdpath('data') .. '/mason/bin'
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ':' .. vim.env.PATH
end

-- Only scan this config's own lsp/ dir: plugins on the runtimepath ship their own
-- lsp/*.lua (mason-lspconfig has after/lsp/omnisharp_mono.lua), which would otherwise
-- end up in ensure_installed once those plugins are loaded.
local function get_servers()
  local servers = {}
  for _, config_path in ipairs(vim.fn.glob(vim.fn.stdpath('config') .. '/lsp/*.lua', false, true)) do
    table.insert(servers, vim.fn.fnamemodify(config_path, ':t:r'))
  end
  return servers
end

-- Defer `vim.lsp.enable` (which loads `vim.lsp` and scans `lsp/*.lua`) until a file is actually opened.
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  group = vim.api.nvim_create_augroup('lsp-enable-deferred', { clear = true }),
  once = true,
  callback = function()
    vim.lsp.enable(get_servers())
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local opts = { buf = args.buf }

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, vim.tbl_extend('force', opts, { desc = desc }))
    end

    -- Navigation
    map('n', 'gd', vim.lsp.buf.definition, 'Goto Definition')
    map('n', 'gr', '<cmd>Telescope lsp_references<cr>', 'References')
    map('n', 'gD', vim.lsp.buf.declaration, 'Goto Declaration')
    map('n', 'gI', '<cmd>Telescope lsp_implementations<cr>', 'Goto Implementation')
    map('n', 'gt', '<cmd>Telescope lsp_type_definitions<cr>', 'Goto Type Definition')

    -- Diagnostics
    map('n', '<c-j>', function()
      vim.diagnostic.jump({ count = vim.v.count1 })
    end, 'Next Diagnostic')
    map('n', '<c-k>', function()
      vim.diagnostic.jump({ count = -vim.v.count1 })
    end, 'Prev Diagnostic')

    -- Code actions
    map({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, 'Code Action')
    map('n', '<leader>cr', vim.lsp.buf.rename, 'Rename')
    map('n', '<F2>', vim.lsp.buf.rename, 'Rename')
    vim.api.nvim_create_user_command('Rename', function()
      vim.lsp.buf.rename()
    end, {})

    -- Document symbols
    map('n', '<C-S-R>', function()
      require('telescope.builtin').lsp_document_symbols()
    end, 'Document Symbols')

    -- Signature help in insert mode
    map('i', '<c-k>', vim.lsp.buf.signature_help, 'Signature Help')

    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end

    -- Inlay hints
    if client:supports_method('textDocument/inlayHint') then
      vim.lsp.inlay_hint.enable(true)
    end

    -- Document colors
    vim.lsp.document_color.enable(true, { bufnr = args.buf }, { style = 'background' })

    -- Code lens
    if client:supports_method('textDocument/codeLens') then
      vim.lsp.codelens.enable(true)
    end

    -- LSP folding (prefer over treesitter when available)
    if client:supports_method('textDocument/foldingRange') then
      vim.wo.foldmethod = 'expr'
      vim.wo.foldexpr = 'v:lua.vim.lsp.foldexpr()'
      vim.wo.foldtext = 'v:lua.vim.lsp.foldtext()'
    end

    -- Linked editing (e.g., auto-rename HTML tags)
    if vim.lsp.linked_editing_range and client:supports_method('textDocument/linkedEditingRange') then
      vim.lsp.linked_editing_range.enable(true)
    end
  end,
})

return {
  {
    'mason-org/mason.nvim',
    cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonUninstallAll', 'MasonLog', 'MasonUpdate' },
    opts = {},
  },
  {
    'mason-org/mason-lspconfig.nvim',
    cmd = { 'LspInstall', 'LspUninstall' },
    event = 'VeryLazy',
    dependencies = {
      'mason-org/mason.nvim',
    },
    opts = function()
      return {
        ensure_installed = get_servers(),
      }
    end,
  },
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    'Wansmer/symbol-usage.nvim',
    event = 'LspAttach',
    opts = {
      vt_position = 'end_of_line',
    },
  },
  {
    'stevearc/conform.nvim',
    cmd = { 'Format', 'ConformInfo' },
    opts = {
      formatters_by_ft = {
        lua = { 'stylua' },
      },
    },
    config = function(_, opts)
      require('conform').setup(opts)

      vim.api.nvim_create_user_command('Format', function(args)
        local range = nil
        if args.count ~= -1 then
          local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
          range = {
            start = { args.line1, 0 },
            ['end'] = { args.line2, end_line:len() },
          }
        end
        require('conform').format({ async = true, lsp_fallback = true, range = range })
      end, { range = true })
    end,
  },
  {
    'mfussenegger/nvim-lint',
    event = { 'BufWritePost', 'InsertLeave', 'VeryLazy' },
    config = function()
      local lint = require('lint')

      lint.linters_by_ft = {
        lua = { 'luacheck' },
      }

      local function run_lint()
        -- luacheck reads the buffer from stdin and looks for .luacheckrc upward from its cwd,
        -- so run it from the file's directory to pick up per-directory configs.
        local dir = vim.fn.expand('%:p:h')
        lint.try_lint(nil, { cwd = vim.fn.isdirectory(dir) == 1 and dir or nil })
      end

      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = vim.api.nvim_create_augroup('lint', { clear = true }),
        callback = run_lint,
      })

      run_lint()
    end,
  },
}
