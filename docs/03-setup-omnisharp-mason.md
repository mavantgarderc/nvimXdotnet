
# Setup: OmniSharp via Mason + lazy.nvim

This doc shows how to:

- Install **OmniSharp** via Mason
- Configure `nvim-lspconfig` for C#, F#, VB.NET
- Mirror Visual Studio‑like behavior in Neovim

---

## 1. Install Mason and Mason LSP config (lazy.nvim)

In your Neovim config, with **lazy.nvim**:

```lua
-- config/lua/plugins/dotnet-lsp.lua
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
    dependencies = { "neovim/nvim-lspconfig", "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "omnisharp",
        },
        automatic_installation = true,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "Hoffs/omnisharp-extended-lsp.nvim",
    },
    config = function()
      local shared = require("nvimx.lsp.shared")
      local caps = shared.get_capabilities()

      shared.setup_diagnostics()

      -- Configure OmniSharp via our custom module
      require("nvimx.lsp.omnisharp").setup(caps)
    end,
  },
}
```
````
````

- This ensures **Mason** and **Mason LSP config** are installed.
- `ensure_installed = { "omnisharp" }` tells Mason to install OmniSharp.
- `nvimx.lsp.omnisharp` is where the real OmniSharp config lives.

---

## 2. OmniSharp LSP config (trimmed from your config)

Copy this to:  
`config/lua/nvimx/lsp/omnisharp.lua`

```lua
-- nvimx/lsp/omnisharp.lua
-- OmniSharp setup focused on C#/F#/VB.NET projects.

local M = {}

-- Find project root by solution / project files.
local function find_project_root(arg)
  local fname = arg
  if type(fname) == "number" then
    fname = vim.api.nvim_buf_get_name(fname)
  end
  if not fname or fname == "" then
    return nil
  end

  local patterns = {
    "*.sln",
    "*.csproj",
    "*.fsproj",
    "*.vbproj",
    "project.json",
    "omnisharp.json",
  }

  local match = vim.fs.find(patterns, { upward = true, path = fname })
  if match and match[1] then
    return vim.fs.dirname(match[1])
  end
  return nil
end

-- Prefer Mason's OmniSharp install, but fall back to global locations.
local function get_omnisharp_cmd()
  local pid = tostring(vim.fn.getpid())
  local home = os.getenv("HOME")

  local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/omnisharp"
  local mason_pkg = vim.fn.stdpath("data") .. "/mason/packages/omnisharp/omnisharp"

  local candidates = {
    mason_bin,
    mason_pkg,
    "omnisharp",
    "OmniSharp",
    "/usr/local/bin/omnisharp",
    "/usr/bin/omnisharp",
    home .. "/.local/bin/omnisharp",
    home .. "/.dotnet/tools/omnisharp",
  }

  for _, path in ipairs(candidates) do
    if vim.fn.executable(path) == 1 then
      return { path, "--languageserver", "--hostPID", pid }
    end
  end

  vim.notify(
    "OmniSharp executable not found.\n" ..
    "Install via Mason (:Mason -> omnisharp) or as a dotnet tool:\n" ..
    "  dotnet tool install -g omnisharp",
    vim.log.levels.ERROR
  )
  return nil
end

function M.setup(capabilities)
  -- Delay to avoid racing with Mason startup on VimEnter
  vim.defer_fn(function()
    local ok_lsp, lspconfig = pcall(require, "lspconfig")
    if not ok_lsp then
      vim.notify("[nvimx.omnisharp] nvim-lspconfig not found", vim.log.levels.WARN)
      return
    end

    local ok_ext, extended = pcall(require, "omnisharp_extended")
    if not ok_ext then
      extended = {}
    end

    local cmd = get_omnisharp_cmd()
    if not cmd then
      return
    end

    local merged_caps = vim.tbl_deep_extend(
      "force",
      capabilities or {},
      extended.capabilities or {}
    )

    local ok_setup, err = pcall(function()
      lspconfig.omnisharp.setup({
        cmd = cmd,
        capabilities = merged_caps,
        root_dir = find_project_root,
        filetypes = { "cs", "vb", "razor", "cshtml" },
        init_options = {
          AutomaticWorkspaceInit = true,
          StartupTimeout = 30000,
        },
        settings = {
          FormattingOptions = {
            EnableEditorConfigSupport = true,
            OrganizeImports = true,
            NewLine = "\n",
            UseTabs = false,
            TabSize = 4,
            IndentationSize = 4,
            SpacingAroundBinaryOperator = "single",
            WrappingPreserveSingleLine = true,
            WrappingKeepStatementsOnSingleLine = true,
          },
          MsBuild = { LoadProjectsOnDemand = false },
          RoslynExtensionsOptions = {
            EnableAnalyzersSupport = true,
            EnableImportCompletion = true,
            EnableDecompilationSupport = true,
            DocumentAnalysisTimeoutMs = 30000,
            LocationTimeout = 10000,
          },
          inlayHints = {
            enable = true,
            parameterHints = true,
            chainingHints = true,
          },
          Sdk = { IncludePrereleases = true },
          enableRoslynAnalyzers = true,
          enableEditorConfigSupport = true,
          enableMsBuildLoadProjectsOnDemand = false,
          waitForDebugger = false,
          loggingLevel = "information",
        },
        on_attach = function(client, bufnr)
          -- Enable semantic tokens if supported
          if client.server_capabilities.semanticTokensProvider then
            vim.lsp.semantic_tokens.start(bufnr, client.id)
          end

          -- Inlay hints if supported
          if client.server_capabilities.inlayHintProvider then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
          end
        end,
      })
    end)

    if not ok_setup then
      vim.notify("[nvimx.omnisharp] setup failed: " .. tostring(err), vim.log.levels.WARN)
    end
  end, 100)
end

return M
```

This is your OmniSharp logic, trimmed and:

- **Mason‑first** (`mason/bin/omnisharp` preferred).
- Self‑contained (no dependency on your private `lsp.shared` or `core.keymaps`).
- Still supports `.sln`, `*.csproj`, `*.fsproj`, `*.vbproj`.
