-- LSP + Mason + OmniSharp + Conform

return {
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "omnisharp" },
        automatic_installation = true,
      })
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "csharpier",
        },
        run_on_start = true,
        auto_update = false,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "Hoffs/omnisharp-extended-lsp.nvim",
      "stevearc/conform.nvim",
    },
    config = function()
      local shared = require("nvimx.lsp.shared")
      local caps = shared.get_capabilities()

      shared.setup_diagnostics()
      shared.setup_conform()
      shared.setup_format_keymap()

      require("nvimx.lsp.omnisharp").setup(caps)
    end,
  },
}
