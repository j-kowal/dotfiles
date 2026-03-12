return {
  -- Image preview in neovim (works with Ghostty/Kitty graphics protocol)
  {
    "3rd/image.nvim",
    event = "VeryLazy",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      backend = "kitty",
      integrations = {
        markdown = {
          enabled = true,
          clear_in_insert_mode = true,
          only_render_image_at_cursor = false,
        },
        neorg = { enabled = false },
        html = { enabled = true },
        css = { enabled = true },
      },
      max_width = 100,
      max_height = 30,
      max_height_window_percentage = 40,
      max_width_window_percentage = 70,
      kitty_method = "normal",
    },
  },
}
