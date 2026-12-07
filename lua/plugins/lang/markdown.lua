return {
  {
    'iamcco/markdown-preview.nvim',
    ft = 'markdown',
    -- mkdp#util#install() is supposed to download a prebuilt binary into
    -- app/bin, but it left nothing there. Install the node deps instead so the
    -- plugin runs app/index.js with the system node.
    build = 'cd app && yarn install --frozen-lockfile',
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    cond = function()
      return not vim.g.vscode
    end,
    ft = 'markdown',
    opts = {
      heading = {
        -- Width of the heading background:
        --  block: width of the heading text
        --  full:  full width of the window
        -- Can also be a list of the above values in which case the 'level' is used
        -- to index into the list using a clamp
        width = 'block',
      },
      sign = {
        enabled = false,
      },
    },
  },
}
