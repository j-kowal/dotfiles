return {
  -- Neotest: vitest adapter for JS/TS testing
  {
    "nvim-neotest/neotest",
    dependencies = {
      "marilari88/neotest-vitest",
      "nvim-neotest/neotest-jest",
    },
    opts = {
      adapters = {
        ["neotest-vitest"] = {},
        ["neotest-jest"] = {
          jestCommand = "npx jest",
          cwd = function()
            return vim.fn.getcwd()
          end,
        },
      },
    },
  },
}
