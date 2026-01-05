# neotest-dotnet cheats

Running .NET tests from Neovim using **neotest-dotnet**.

Assumes:

- `dotnet test` works in shell.
- `neotest` + `neotest-dotnet` configured via `nvimx.test.neotest-dotnet`.

## Key mappings (example)

```lua
local neotest = require("neotest")

vim.keymap.set("n", "<leader>tt", function()
  neotest.run.run()
end, { desc = "Run nearest test" })

vim.keymap.set("n", "<leader>tf", function()
  neotest.run.run(vim.fn.expand("%"))
end, { desc = "Run tests in file" })

vim.keymap.set("n", "<leader>ta", function()
  neotest.run.run({ suite = true })
end, { desc = "Run entire suite" })

vim.keymap.set("n", "<leader>ts", function()
  neotest.summary.toggle()
end, { desc = "Toggle test summary" })

vim.keymap.set("n", "<leader>to", function()
  neotest.output.open({ enter = true, auto_close = true })
end, { desc = "Open test output" })

vim.keymap.set("n", "<leader>tS", function()
  neotest.stop()
end, { desc = "Stop tests" })
```

## Usage

- **Run nearest test** (cursor inside a test):

  ```text
  <leader>tt
  ```

- **Run all tests in current file**:

  ```text
  <leader>tf
  ```

- **Run entire test suite**:

  ```text
  <leader>ta
  ```

- **View results summary**:

  ```text
  <leader>ts
  ```

  - Navigate with cursor, press `<CR>` to run selected test.

- **Open detailed output of a test**:

  ```text
  <leader>to
  ```

- **Stop running tests**:

  ```text
  <leader>tS
  ```

## Tips

- Keep one Neovim instance in the solution root; neotest discovers projects relative to CWD.
- Use neotest summary to quickly rerun failing tests.
- Combine with DAP if you want to debug a specific failing test.
