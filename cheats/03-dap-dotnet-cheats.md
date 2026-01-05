# DAP .NET cheats

Debugging .NET Core apps with **nvim-dap** + **netcoredbg**.

Assumes:

- `netcoredbg` installed and symlinked as `/usr/bin/netcoredbg`.
- `nvimx.dap.dotnet` module is configured.

## Key commands (example mappings)

Assuming:

```lua
local dap = require("dap")
local dapui = require("dapui")

vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>dc", dap.continue,          { desc = "Start/Continue" })
vim.keymap.set("n", "<leader>do", dap.step_over,         { desc = "Step over" })
vim.keymap.set("n", "<leader>di", dap.step_into,         { desc = "Step into" })
vim.keymap.set("n", "<leader>dO", dap.step_out,          { desc = "Step out" })
vim.keymap.set("n", "<leader>du", dapui.toggle,          { desc = "Toggle DAP UI" })
```

## Typical workflow

1. **Build** the project once:

   ```bash
   dotnet build
   ```

2. Open Neovim in project root and the main `.cs` file.

3. Set breakpoints:

   ```text
   <leader>db
   ```

4. Start debug:

   ```text
   <leader>dc
   ```

   - You’ll be prompted whether to rebuild (`dotnet build`).
   - Then `nvimx.dap.dotnet` will try to auto‑find a DLL in `bin/Debug/net*/`.

5. If multiple DLLs found:
   - It prints a found DLL and prompts:
     - Use found one
     - Or choose a different path

6. Use step commands:
   - Step over: `<leader>do`
   - Step into: `<leader>di`
   - Step out: `<leader>dO`

7. Inspect:
   - `dap-ui` opens automatically on attach/launch.
   - Use its panels for variables, stacktrace, breakpoints.

## Alternate config

Use “No Build” configuration:

- `Launch - .NET Core (No Build)` – starts directly with found/selected DLL (skips build prompt).

This is useful when you have a build/watch process already running (`dotnet watch` etc.).
