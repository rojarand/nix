return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'master',
    build = ':TSUpdate',
    config = function()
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
