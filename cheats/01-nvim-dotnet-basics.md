
# Neovim + .NET basics

Quick reference for everyday .NET work with Neovim.

## Setup checklist (once per machine)

- [.NET SDK on Linux](https://github.com/mavantgarderc/linuxXdotnet)
- Neovim ≥ 0.9 installed
- Plugin manager: `lazy.nvim`
- In Neovim:

  ```vim
  :Mason
  ```

  Ensure:

  - `omnisharp` installed
  - `csharpier` installed

## Basic workflow

1. **Open a solution/project**

   ```bash
   cd /path/to/YourSolution
   nvim
   ```

2. **Confirm LSP is attached**

   In Neovim:

   ```vim
   :LspInfo
   ```

   You should see a client named `omnisharp` attached to `cs` buffers.

3. **Essential actions (recommended keymaps)**

   You can map, for example:

   - Go to definition: `<leader>gd`
   - Find references: `<leader>gr`
   - Hover docs: `<leader>K`
   - Rename symbol: `<leader>grn`
   - Code action (quick fix): `<leader>ca`
   - Diagnostics float: `<leader>e`
   - Next/prev diagnostic: `<leader>]d` / `<leader>[d`

4. **Format code**

   - Format current buffer:

     ```vim
     :Format
     ```

   - Or map:

     ```lua
     vim.keymap.set("n", "<leader>gf", "<cmd>Format<cr>", { desc = "Format buffer" })
     ```

   Uses **CSharpier** for C# if you followed the Conform setup.

5. **Run tests**

   With `neotest-dotnet` configured:

   - Run nearest test: `<leader>tt`
   - Run tests in file: `<leader>tf`
   - Run full suite: `<leader>ta`
   - Toggle summary: `<leader>ts`
   - Open output: `<leader>to`

6. **Debug**

   With `nvim-dap` + `netcoredbg`:

   - Toggle breakpoint: `<leader>db`
   - Start/continue: `<leader>dc`
   - Step over: `<leader>do`
   - Step into: `<leader>di`
   - Step out: `<leader>dO`
   - Toggle DAP UI: `<leader>du`

## Quick health checks

- LSP status:

  ```vim
  :LspInfo
  ```

- Mason packages:

  ```vim
  :Mason
  ```

- Check `omnisharp` binary:

  ```vim
  :!omnisharp --version
  ```

- Check `csharpier`:

  ```vim
  :!csharpier --version
  ```
```

---

