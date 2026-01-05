# Architecture: Neovim + .NET

How the pieces fit together to give a VS‑like .NET experience in Neovim.

---

## 1. Big picture

Core components:

- **Neovim** – Editor
- **Plugins (lazy.nvim managed)**:
  - `nvim-lspconfig` – LSP client
  - `mason.nvim` + `mason-lspconfig.nvim` – LSP installer / manager
  - `omnisharp` – .NET language server
  - `nvim-cmp` + `LuaSnip` – completion + snippets
  - `conform.nvim` – formatting (CSharpier, etc.)
  - `nvim-dap` + `nvim-dap-ui` – debugging UI
  - `netcoredbg` – .NET Core debug adapter
  - `neotest` + `neotest-dotnet` – test running

---

## 2. OmniSharp and LSP

OmniSharp provides:

- IntelliSense (completion)
- Navigation:
  - definition / type definition / implementation
  - references
- Code actions:
  - add missing usings
  - organize usings
  - remove unused usings
- Inlay hints (parameter / chaining)
- Basic formatting + analyzers (Roslyn)

Neovim talks to OmniSharp via LSP:

- `nvim-lspconfig` registers `omnisharp` server.
- `mason-lspconfig` ensures OmniSharp is installed.
- Your config sets:
  - `root_dir` detection (via `*.sln`, `*.csproj`, `*.fsproj`, `*.vbproj`)
  - `cmd` (OmniSharp executable; first from Mason, then fallbacks)
  - settings mirroring what you want from VS 2022 (analyzers, import completion, etc.)

---

## 3. Completion (nvim-cmp)

`nvim-cmp` glues:

- LSP completion (`cmp-nvim-lsp`)
- Snippets (`LuaSnip`)
- Buffer suggestions

Key aspects:

- Triggered on typing or `<C-Space>`
- `<Tab>` / `<S-Tab>` to navigate items
- `<C-y>` to confirm

The config in `config/lua/nvimx/cmp/init.lua` is trimmed from your current `cmp.lua`, with:

- Nerd font support (if available)
- Nice icons (when fonts allow)
- Shortened label width
- Standard Neovim‑friendly mappings

---

## 4. Formatting: CSharpier and dotnet format

We use `conform.nvim` to orchestrate formatting:

- For C#:
  - Default: **CSharpier** (`csharpier`)
  - Optional: `dotnet format` (documented in `docs/04-formatting-and-csharpier.md`)
- For other langs:
  - Prettier, black, goimports, etc. (same pattern as your existing config)

Behavior:

- `:Format` command
- Optional **format on save**, with a toggle per buffer
- OmniSharp is **excluded** as a formatter by default, just like in your current setup.

---

## 5. Debugging: nvim-dap + netcoredbg

`nvim-dap` is the core debug protocol client.

We use:

- Adapter: `coreclr` via `netcoredbg`:

  ```text
  command = "/usr/bin/netcoredbg"
  args = { "--interpreter=vscode" }
  ```

- Configurations for C#:
  - “Launch – .NET Core” (with optional rebuild)
  - “Launch – .NET Core (No Build)”

Your DAP module (`config/lua/nvimx/dap/dotnet.lua`) includes:

- Auto‑open/close of `dapui`
- Helper to **find the right DLL** in `bin/Debug/net*/`
- Optional prompt to rebuild first (`dotnet build`)

This gives a Visual Studio‑like:

- Set breakpoint → Start debug → Step / continue → Inspect variables.

---

## 6. Tests: neotest-dotnet

`neotest-dotnet` wraps `dotnet test`:

- Run test under cursor
- Run tests in current file
- Run all tests in project/solution
- See results and diagnostics inline

It integrates with DAP for debugging tests when using the right strategy.

---

## 7. UX and keymaps

Key behaviors:

- LSP keymaps (e.g. `lsp.info`, `code_action`, rename, diagnostics)
- OmniSharp‑specific:
  - `<leader>cu` – add missing usings
  - `<leader>co` – organize imports
  - `<leader>cr` – remove unnecessary usings
- Diagnostics:
  - floating windows, signs, virtual text
  - inlay hints turned on when server supports it
- Toggle format‑on‑save on a per‑buffer basis

All of this is captured in:

- `nvimx/lsp/shared.lua` – diagnostics, format, inlay hints, generic UX
- (Optional) separate keymap module if you want to clone VS habits more closely.
