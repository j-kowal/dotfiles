return {
  -- Toggleterm for PlatformIO commands
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {
      size = 15,
      open_mapping = [[<C-\>]],
      direction = "horizontal",
    },
    keys = {
      {
        "<leader>pu",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio run --target upload", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: Upload",
      },
      {
        "<leader>pb",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio run", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: Build",
      },
      {
        "<leader>pm",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio device monitor", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: Serial Monitor",
      },
      {
        "<leader>pc",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio run --target clean", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: Clean",
      },
      {
        "<leader>pi",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio init --board esp32dev", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: Init ESP32 project",
      },
      {
        "<leader>pl",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio lib install", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: Install libraries",
      },
      {
        "<leader>pd",
        function()
          require("toggleterm.terminal").Terminal
            :new({ cmd = "pio device list", close_on_exit = false })
            :toggle()
        end,
        desc = "PlatformIO: List devices",
      },
    },
  },

  -- clangd for C/C++ (PlatformIO/ESP32 projects)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--query-driver=**",
            "--compile-commands-dir=.pio",
          },
          filetypes = { "c", "cpp", "objc", "objcpp" },
        },
      },
    },
  },
}
