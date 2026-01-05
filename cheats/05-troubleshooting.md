# Troubleshooting (Neovim + .NET)

Common problems and quick checks.

---

## OmniSharp not starting / no LSP features

Symptoms:

- `:LspInfo` shows no client for `cs` buffers.
- No completion, go‑to‑definition, etc.

Checks:

1. Mason status:

   ```vim
   :Mason
   ```

Ensure:

- `omnisharp` is installed.
- Its binary path exists: `~/.local/share/nvim/mason/bin/omnisharp` (default).

2. In Neovim Lua:

   ```lua
   print(vim.fn.executable(vim.fn.stdpath("data") .. "/mason/bin/omnisharp"))
   ```

   - Should print `1` if executable.

3. Confirm your OmniSharp setup is called:
   - `nvimx.lsp.omnisharp.setup(capabilities)` must be executed in your LSP config.

---

## Completion not working

Symptoms:

- No suggestions when typing.
- `<C-Space>` does nothing.

Checks:

1. Ensure `nvim-cmp` is installed and configured.

2. Test in Neovim:

   ```vim
   :lua print(require("cmp").visible())
   ```

   - After triggering completion, should show `true`.

3. Ensure LSP capabilities are passed:
   - `get_capabilities()` from `nvimx.lsp.shared` is used when setting up OmniSharp.

---

## CSharpier not formatting

Symptoms:

- `:Format` does nothing or errors.
- No changes on save for C#.

Checks:

1. Mason:

   ```vim
   :Mason
   ```

   Ensure `csharpier` is installed.

2. From shell:

   ```bash
   csharpier --version
   ```

   If not found:
   - Install via Mason or:

     ```bash
     dotnet tool install -g csharpier
     ```

3. Confirm Conform setup includes:

   ```lua
   formatters_by_ft = {
     cs = { "csharpier" },
   }
   ```

4. Check format‑on‑save flag:
   - If you use `vim.b.lsp_format_on_save`, ensure it’s not `false` for this buffer.

---

## DAP / netcoredbg issues

Symptoms:

- Debugging doesn’t start.
- Errors about adapter not found.

Checks:

1. Confirm netcoredbg is installed:

   ```bash
   netcoredbg --version
   ```

2. Ensure adapter config uses the right path:

   ```lua
   dap.adapters.coreclr = {
     type = "executable",
     command = "/usr/bin/netcoredbg", -- adjust if needed
     args = { "--interpreter=vscode" },
   }
   ```

3. Make sure `dotnet build` succeeds in the solution:

   ```bash
   dotnet build
   ```

---

## neotest-dotnet not finding tests

Symptoms:

- Running `<leader>tt` prints nothing or errors.
- No tests listed in summary.

Checks:

1. From shell:

   ```bash
   dotnet test
   ```

   If this fails, fix your test project first.

2. Ensure `neotest-dotnet` is loaded:
   - Config must include:

     ```lua
     adapters = {
       require("neotest-dotnet")({}),
     }
     ```

3. Run with verbose logging (see neotest docs) if discovery still fails.

---

## General debugging tips

- Check health (if you use `:checkhealth`):

  ```vim
  :checkhealth
  ```

- Inspect LSP logs:
  - Look under: `~/.local/state/nvim/lsp.log` (or your `stdpath("state")`).

- Reduce config to minimal (only LSP + OmniSharp + cmp) when debugging weird issues.
