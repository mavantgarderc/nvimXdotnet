-- DAP + UI for .NET

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    keys = { "<leader>d" },
    config = function()
      require("nvimx.dap.dotnet").setup()
    end,
  },
}
