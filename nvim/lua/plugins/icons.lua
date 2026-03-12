return {
  -- Rich file icons
  {
    "nvim-tree/nvim-web-devicons",
    lazy = false,
    opts = {
      color_icons = true,
      default = true,
      strict = true,
    },
  },

  -- Neo-tree with fancy icons
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      -- Don't open on startup, only on toggle
      open_files_do_not_replace_types = { "terminal", "trouble", "qf" },
      close_if_last_window = true,
      default_component_configs = {
        icon = {
          folder_closed = "",
          folder_open = "",
          folder_empty = "",
          folder_empty_open = "",
          default = "󰈙",
        },
        modified = {
          symbol = "●",
        },
        git_status = {
          symbols = {
            added = "",
            modified = "",
            deleted = "",
            renamed = "󰁕",
            untracked = "",
            ignored = "",
            unstaged = "󰄱",
            staged = "",
            conflict = "",
          },
        },
        diagnostics = {
          symbols = {
            hint = "󰌵",
            info = "",
            warn = "",
            error = "",
          },
        },
      },
      filesystem = {
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
        },
        hijack_netrw_behavior = "disabled",
      },
    },
  },
}
