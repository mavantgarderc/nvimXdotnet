# Testing with neotest-dotnet

Run and inspect `.NET` tests from Neovim using:

- `neotest`
- `neotest-dotnet`
- `dotnet test` under the hood

---

## 1. Install plugins (lazy.nvim)

Add a spec, e.g. `config/lua/plugins/dotnet-tests.lua`:

```lua
return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "Issafalcon/neotest-dotnet",
    },
    keys = { "<leader>t" },
    config = function()
      require("nvimx.test.neotest-dotnet").setup()
    end,
  },
}
```

---

## 2. Neotest .NET setup

`config/lua/nvimx/test/neotest-dotnet.lua`:

```lua
-- nvimx/test/neotest-dotnet.lua
-- Basic neotest configuration for .NET projects.

local M = {}

function M.setup()
  local neotest = require("neotest")

  neotest.setup({
    adapters = {
      require("neotest-dotnet")({
        -- You can customize here:
        -- dotnet_additional_args = { "--verbosity", "minimal" },
        -- discovery_root = "solution", -- or "project"
      }),
    },
  })

  local map = vim.keymap.set

  map("n", "<leader>tt", function()
    neotest.run.run()
  end, { desc = "Run nearest test" })

  map("n", "<leader>tf", function()
    neotest.run.run(vim.fn.expand("%"))
  end, { desc = "Run tests in file" })

  map("n", "<leader>ta", function()
    neotest.run.run({ suite = true })
  end, { desc = "Run all tests (suite)" })

  map("n", "<leader>to", function()
    neotest.output.open({ enter = true, auto_close = true })
  end, { desc = "Open test output" })

  map("n", "<leader>ts", function()
    neotest.summary.toggle()
  end, { desc = "Toggle test summary" })

  map("n", "<leader>tS", function()
    neotest.stop()
  end, { desc = "Stop running tests" })
end

return M
```

---

## 3. Requirements

- A .NET test project (xUnit, NUnit, MSTest) in your solution.
- `dotnet test` must work from the shell at the project/solution root.

Test from shell:

```bash
dotnet test
```

If that passes, neotest-dotnet should also work.

---

## 4. Usage patterns

### 4.1 Run nearest test

- Put cursor inside a `[Fact]` / `[Test]` / `TestMethod`.
- Press:

  ```text
  <leader>tt
  ```

Neotest will:

- Discover the test
- Run `dotnet test` with the necessary filters
- Show result (pass/fail) inline + in the summary.

### 4.2 Run all tests in current file

```text
<leader>tf
```

### 4.3 Run the whole suite

```text
<leader>ta
```

### 4.4 Inspect output and failures

- Summary panel:

  ```text
  <leader>ts
  ```

- Detailed output for the last run / test under cursor:

  ```text
  <leader>to
  ```

---

## 5. Integration with DAP (debugging tests)

You can wire neotest to use DAP strategies (run tests under debugger), but that’s optional.

Common pattern:

- Configure neotest-dotnet with a DAP strategy.
- Or simply run tests via neotest for quick feedback, and use `nvim-dap` configured in `docs/05-debugging-dap-dotnet.md` when you need a full debug session.

For many workflows:

- “Red/green” → Neotest (fast feedback)
- Deep diagnosis → `nvim-dap` on specific failing scenarios.
