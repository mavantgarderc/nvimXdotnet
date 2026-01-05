# OmniSharp cheats

Key OmniSharp/LSP actions you’ll use daily.

> Note: Keybindings are **examples**. Map them however you like; these assume `<leader>` is `\` or space.

## Navigation

- Go to definition:

  ```lua
  vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, { desc = "Go to definition" })
  ```

- Go to declaration:

  ```lua
  vim.keymap.set("n", "<leader>gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
  ```

- Go to implementation:

  ```lua
  vim.keymap.set("n", "<leader>gi", vim.lsp.buf.implementation, { desc = "Go to implementation" })
  ```

- Go to type definition:

  ```lua
  vim.keymap.set("n", "<leader>go", vim.lsp.buf.type_definition, { desc = "Go to type definition" })
  ```

- Find references:

  ```lua
  vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, { desc = "Find references" })
  ```

## Info & docs

- Hover documentation:

  ```lua
  vim.keymap.set("n", "<leader>K", vim.lsp.buf.hover, { desc = "Hover docs" })
  ```

- Signature help (function parameters):

  ```lua
  vim.keymap.set("n", "<leader>gs", vim.lsp.buf.signature_help, { desc = "Signature help" })
  ```

## Refactoring

- Rename symbol:

  ```lua
  vim.keymap.set("n", "<leader>grn", vim.lsp.buf.rename, { desc = "Rename symbol" })
  ```

- Code actions (quick fixes, refactors):

  ```lua
  vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
  ```

## Diagnostics

- Floating diagnostic:

  ```lua
  vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Line diagnostics" })
  ```

- Next/prev diagnostic:

  ```lua
  vim.keymap.set("n", "<leader>]d", function() vim.diagnostic.jump({ count = 1 }) end, { desc = "Next diagnostic" })
  vim.keymap.set("n", "<leader>[d", function() vim.diagnostic.jump({ count = -1 }) end, { desc = "Prev diagnostic" })
  ```

- Next/prev **error** only:

  ```lua
  vim.keymap.set("n", "<leader>]e", function()
    vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
  end, { desc = "Next error" })

  vim.keymap.set("n", "<leader>[e", function()
    vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
  end, { desc = "Prev error" })
  ```

## OmniSharp‑specific actions (C#)

Assuming `omnisharp` is attached and supports these code actions:

- Add missing `using` directives:

  ```lua
  vim.keymap.set("n", "<leader>cu", function()
    vim.lsp.buf.code_action({
      context = {
        only = { "source.addMissingImports" },
        diagnostics = vim.diagnostic.get(0),
      },
      apply = true,
    })
  end, { desc = "Add missing usings" })
  ```

- Organize usings:

  ```lua
  vim.keymap.set("n", "<leader>co", function()
    vim.lsp.buf.code_action({
      context = {
        only = { "source.organizeImports" },
        diagnostics = vim.diagnostic.get(0),
      },
      apply = true,
    })
  end, { desc = "Organize usings" })
  ```

- Remove unnecessary usings:

  ```lua
  vim.keymap.set("n", "<leader>cr", function()
    vim.lsp.buf.code_action({
      context = {
        only = { "source.removeUnnecessaryImports" },
        diagnostics = vim.diagnostic.get(0),
      },
      apply = true,
    })
  end, { desc = "Remove unnecessary usings" })
  ```

## Inlay hints

Toggle inlay hints (if server supports them):

```lua
vim.keymap.set("n", "<leader>lh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
```

OmniSharp settings in `nvimx.lsp.omnisharp` enable parameter & chaining hints by default when supported.
