# Formatting: CSharpier and `dotnet format`

How to get **Visual Studio–like** formatting for C# (and friends) in Neovim:

- `csharpier` as the primary formatter (like VS “Format document”).
- Optional `dotnet format` for project‑wide cleanup.
- Orchestration via **conform.nvim**.

---

## 1. Install CSharpier

### 1.1 Via Mason (recommended)

In Neovim:

```vim
:Mason
```

- Search for `csharpier` and install it, or run:

```vim
:MasonInstall csharpier
```

Mason will put `csharpier` on a known path that Conform can use.

### 1.2 As a .NET tool (alternative)

From shell:

```bash
dotnet tool install -g csharpier
```

This installs `csharpier` to `~/.dotnet/tools/csharpier`.

Make sure that’s on your `PATH`:

```bash
echo 'export PATH="$PATH:$HOME/.dotnet/tools"' >> ~/.bashrc
source ~/.bashrc
```

---

## 2. Configure Conform for C#

Example Conform setup (very close to your main config):

```lua
-- Example: nvimx/lsp/formatting.lua (or inside nvimx/lsp/shared.lua)
local M = {}

function M.setup_conform()
  local conform = require("conform")

  conform.setup({
    formatters_by_ft = {
      lua  = { "stylua" },
      cs   = { "csharpier" }, -- primary C# formatter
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
    -- Format on save for all filetypes (can be toggled per buffer)
    format_on_save = function(bufnr)
      if vim.b[bufnr].lsp_format_on_save == false then
        return
      end
      return { timeout_ms = 3000, lsp_fallback = true }
    end,
  })

  -- :Format command
  vim.api.nvim_create_user_command("Format", function()
    conform.format({ async = true, lsp_fallback = true })
  end, { desc = "Format current buffer with Conform" })
end

return M
```

Usage:

- `:Format` → runs `csharpier` on C# files.
- On save: will also format (unless buffer has `vim.b.lsp_format_on_save = false`).

---

## 3. C# formatting behavior

In your **LSP formatting** you explicitly skip OmniSharp as a formatter:

```lua
vim.lsp.buf.format({
  async = true,
  filter = function(client)
    return client.name ~= "omnisharp"
  end,
})
```

Why:

- OmniSharp has formatting capabilities but:
  - CSharpier is more opinionated and consistent.
  - `dotnet format` can be used for solution‑wide cleanup.

So the flow is:

- **Everyday formatting**: CSharpier via Conform (`:Format` or on save).
- **Occasional bigger cleanup**: `dotnet format` from the shell.

---

## 4. Using `dotnet format`

For project/solution‑wide formatting and analyzer fixes:

```bash
dotnet format
```

Common options:

```bash
dotnet format --verify-no-changes       # CI: ensure formatted
dotnet format whitespace
dotnet format style
dotnet format analyzers
```

You can wire a simple Neovim command:

```lua
vim.api.nvim_create_user_command("DotnetFormat", function()
  vim.fn.jobstart("dotnet format", {
    stdout_buffered = true,
    stderr_buffered = true,
    on_stdout = function(_, data)
      if data then
        vim.notify(table.concat(data, "\n"), vim.log.levels.INFO)
      end
    end,
    on_stderr = function(_, data)
      if data then
        vim.notify(table.concat(data, "\n"), vim.log.levels.WARN)
      end
    end,
  })
end, { desc = "Run `dotnet format` in cwd" })
```

---

## 5. Format‑on‑save toggle (per buffer)

Pattern similar to your existing LSP keymaps:

```lua
-- Toggle format on save for current buffer
vim.keymap.set("n", "<leader>tf", function()
  if vim.b.lsp_format_on_save then
    vim.b.lsp_format_on_save = false
    vim.notify("LSP/Conform format on save disabled for buffer", vim.log.levels.INFO)
  else
    vim.b.lsp_format_on_save = true
    vim.notify("LSP/Conform format on save enabled for buffer", vim.log.levels.INFO)
  end
end, { desc = "Toggle format on save" })
```

Default behavior:

- `vim.b.lsp_format_on_save` is `nil` → treated as **enabled** by Conform’s `format_on_save`.
- Press `<leader>tf` to disable/enable per file.

---

## 6. Summary

- Use **CSharpier** as your primary C# formatter via Conform.
- Keep `dotnet format` for **project‑wide** cleanup and CI guardrails.
- Skip OmniSharp as a formatter to avoid conflicts.
- Stick to VS‑like expectations:
  - `Format document` → CSharpier (`:Format` / on save).
  - Solution‑wide tidy‑up → `dotnet format`.
