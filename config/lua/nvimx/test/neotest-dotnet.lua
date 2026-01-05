-- nvimx/test/neotest-dotnet.lua
-- Basic neotest-dotnet configuration.

local M = {}

function M.setup()
  local neotest = require("neotest")

  neotest.setup({
    adapters = {
      require("neotest-dotnet")({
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
  end, { desc = "Run entire suite" })

  map("n", "<leader>to", function()
    neotest.output.open({ enter = true, auto_close = true })
  end, { desc = "Open test output" })

  map("n", "<leader>ts", function()
    neotest.summary.toggle()
  end, { desc = "Toggle test summary" })

  map("n", "<leader>tS", function()
    neotest.stop()
  end, { desc = "Stop tests" })
end

return M
