return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'master',
    build = ':TSUpdate',
    config = function()
      -- nvim-treesitter's Markdown injection directive expects a single node,
      -- but Neovim 0.12 passes a list of nodes for each capture. Use Neovim's
      -- bundled query until the plugin supports the new match format.
      vim.treesitter.query.set('markdown', 'injections', table.concat(
        vim.fn.readfile(vim.env.VIMRUNTIME .. '/queries/markdown/injections.scm'), '\n'
      ))
      -- The Nix tree-sitter CLI no longer accepts --no-bindings, which the
      -- nvim-treesitter master branch otherwise passes to `generate`.
      require('nvim-treesitter.install').ts_generate_args = {
        'generate', '--abi', vim.treesitter.language_version,
      }
      require('nvim-treesitter.configs').setup({
        ensure_installed = { 'kotlin', 'swift', 'javascript', 'typescript', 'python', 'cpp', 'c' },
        highlight = { enable = true },
      })
    end,
  },
}
