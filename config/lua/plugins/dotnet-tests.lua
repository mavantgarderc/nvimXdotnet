-- neotest + neotest-dotnet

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
