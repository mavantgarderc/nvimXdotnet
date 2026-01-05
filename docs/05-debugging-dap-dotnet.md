# Debugging .NET with nvim-dap + netcoredbg

This doc wires up:

- `nvim-dap` + `nvim-dap-ui`
- `netcoredbg` as the .NET Core debug adapter
- C# launch configs that:
  - Optionally rebuild (`dotnet build`)
  - Auto‑find the correct DLL to start

Very close to your existing `dap.lua`.

---

## 1. Install netcoredbg

Linux (common pattern):

```bash
sudo mkdir -p /opt/netcoredbg
cd /opt/netcoredbg

# Example: download a release (adjust URL to latest from GitHub)
wget https://github.com/Samsung/netcoredbg/releases/download/latest/netcoredbg-linux-x64.tar.gz
tar xzf netcoredbg-linux-x64.tar.gz

sudo ln -s /opt/netcoredbg/netcoredbg /usr/bin/netcoredbg
```

Verify:

```bash
netcoredbg --version
```

---

## 2. Add plugins (lazy.nvim spec)

Example: `config/lua/plugins/dotnet-dap.lua`:

```lua
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    keys = { "<leader>d" }, -- or use your own mapping group
    config = function()
      require("nvimx.dap.dotnet").setup()
    end,
  },
}
```

This calls into a small module that holds your dotnet‑specific logic.

---

## 3. Dotnet DAP setup

`config/lua/nvimx/dap/dotnet.lua`:

```lua
-- nvimx/dap/dotnet.lua
-- .NET Core debugging with netcoredbg, similar to your existing setup.

local M = {}

local function find_dll_path()
  -- Try to locate a reasonable DLL to debug.
  local patterns = {
    "**/bin/Debug/net*/!(*Test*).dll",
    "**/bin/Debug/net*/*.dll",
    "bin/Debug/net*/*.dll",
    "**/Debug/*.dll",
  }

  for _, pattern in ipairs(patterns) do
    local dll_files = vim.fn.glob(pattern, false, true)
    if dll_files and #dll_files > 0 then
      if #dll_files > 1 then
        local cwd_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
        for _, dll in ipairs(dll_files) do
          if dll:match(cwd_name) then
            return dll
          end
        end
      end
      return dll_files[1]
    end
  end
  return nil
end

local function build_dotnet_project()
  print("Building .NET project...")
  local result = vim.fn.system("dotnet build 2>&1")
  local exit_code = vim.v.shell_error
  if exit_code == 0 then
    print("Build successful")
    return true
  else
    print("Build failed:")
    print(result)
    return false
  end
end

function M.setup()
  local dap = require("dap")
  local dapui = require("dapui")

  dapui.setup()

  dap.listeners.before.attach.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.launch.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.event_terminated.dapui_config = function()
    dapui.close()
  end
  dap.listeners.before.event_exited.dapui_config = function()
    dapui.close()
  end

  -- CoreCLR adapter using netcoredbg
  dap.adapters.coreclr = {
    type = "executable",
    command = "/usr/bin/netcoredbg",
    args = { "--interpreter=vscode" },
  }

  dap.configurations.cs = {
    {
      type = "coreclr",
      name = "Launch - .NET Core",
      request = "launch",
      console = "integratedTerminal",
      program = function()
        if vim.fn.confirm("Rebuild project first?", "&yes\n&no", 2) == 1 then
          if not build_dotnet_project() then
            if vim.fn.confirm("Build failed. Continue anyway?", "&yes\n&no", 2) ~= 1 then
              return nil
            end
          end
        end

        local dll_path = find_dll_path()
        if dll_path then
          print("Found DLL: " .. dll_path)
          local choice = vim.fn.confirm("Use found DLL?\n" .. dll_path, "&yes\n&choose different", 1)
          if choice == 1 then
            return dll_path
          end
        end

        local manual = vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
        if manual == "" then
          print("No DLL specified, canceling debug session")
          return nil
        end
        return manual
      end,
    },
    {
      type = "coreclr",
      name = "Launch - .NET Core (No Build)",
      request = "launch",
      console = "integratedTerminal",
      program = function()
        local dll_path = find_dll_path()
        if dll_path then
          return dll_path
        end
        return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
      end,
    },
  }

  -- Minimal keymaps (you likely have more in your own core.keymaps.dap)
  local map = vim.keymap.set
  map("n", "<leader>dc", dap.continue, { desc = "DAP Continue" })
  map("n", "<leader>db", dap.toggle_breakpoint, { desc = "DAP Toggle Breakpoint" })
  map("n", "<leader>do", dap.step_over, { desc = "DAP Step Over" })
  map("n", "<leader>di", dap.step_into, { desc = "DAP Step Into" })
  map("n", "<leader>dO", dap.step_out, { desc = "DAP Step Out" })
  map("n", "<leader>du", dapui.toggle, { desc = "DAP UI Toggle" })
end

return M
```

---

## 4. Basic debugging workflow

1. Build your project at least once:

   ```bash
   dotnet build
   ```

2. Open Neovim in project root (where `.sln` / `*.csproj` live).
3. Set breakpoints:
   - Cursor on desired line → `<leader>db`

4. Start debugging:
   - `<leader>dc`
   - Choose rebuild & confirm DLL path when prompted.

5. Use:
   - `<leader>do` – step over
   - `<leader>di` – step into
   - `<leader>dO` – step out

6. Inspect variables / call stack:
   - `dap-ui` panes open automatically on launch and close on stop.

This pattern is close to the “Start Debugging” flow in Visual Studio, but with text‑based prompts for build and DLL selection.
