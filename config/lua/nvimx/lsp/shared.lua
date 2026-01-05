-- nvimx/lsp/shared.lua
-- Shared LSP helpers: diagnostics, capabilities, formatting hooks.

local M = {}
local diagnostic = vim.diagnostic

function M.setup_diagnostics()
  diagnostic.config({
    severity_sort = true,
    update_in_insert = false,
    float = {
      border = "rounded",
      source = "if_many",
      header = "",
      prefix = "",
      focusable = false,
      close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
    },
    underline = {
      severity = { diagnostic.severity.ERROR, diagnostic.severity.WARN },
    },
    virtual_text = {
      source = "if_many",
      spacing = 4,
      prefix = "●",
      severity = { min = diagnostic.severity.WARN },
      format = function(d)
        local msg = d.message or ""
        if #msg > 80 then
          msg = msg:sub(1, 77) .. "..."
        end
        return msg
      end,
    },
  })

  if vim.g.have_nerd_font then
    local signs = {
      { name = "DiagnosticSignError", text = "󰅚", texthl = "DiagnosticSignError" },
      { name = "DiagnosticSignWarn",  text = "󰀪", texthl = "DiagnosticSignWarn" },
      { name = "DiagnosticSignInfo",  text = "󰋽", texthl = "DiagnosticSignInfo" },
      { name = "DiagnosticSignHint",  text = "󰌶", texthl = "DiagnosticSignHint" },
    }
    for _, sign in ipairs(signs) do
      vim.fn.sign_define(sign.name, sign)
    end
  end
end

function M.get_capabilities()
  local ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
  local caps = ok and cmp_nvim_lsp.default_capabilities()
    or vim.lsp.protocol.make_client_capabilities()

  caps.textDocument.completion.completionItem.snippetSupport = true
  caps.textDocument.completion.completionItem.resolveSupport = {
    properties = { "documentation", "detail", "additionalTextEdits" },
  }
  caps.textDocument.foldingRange = {
    dynamicRegistration = false,
    lineFoldingOnly = true,
  }

  return caps
end

function M.setup_conform()
  local ok, conform = pcall(require, "conform")
  if not ok then
    vim.notify("[nvimx.lsp.shared] conform.nvim not found", vim.log.levels.WARN)
    return
  end

  conform.setup({
    formatters_by_ft = {
      lua  = { "stylua" },
      cs   = { "csharpier" },
      sql  = { "sqlfluff", "sql-formatter" },
      javascript  = { "prettier" },
      typescript  = { "prettier" },
      json        = { "prettier" },
      html        = { "prettier" },
      css         = { "prettier" },
      python      = { "isort", "black" },
      go          = { "goimports", "gofumpt" },
      sh          = { "shfmt" },
      yaml        = { "prettier" },
      markdown    = { "prettier" },
    },
    format_on_save = function(bufnr)
      if vim.b[bufnr].lsp_format_on_save == false then
        return
      end
      return { timeout_ms = 3000, lsp_fallback = true }
    end,
  })

  vim.api.nvim_create_user_command("Format", function()
    conform.format({ async = true, lsp_fallback = true })
  end, { desc = "Format current buffer with Conform" })
end

function M.setup_format_keymap()
  vim.keymap.set("n", "<leader>gf", function()
    vim.cmd("Format")
  end, { desc = "Format buffer" })
end

return M
