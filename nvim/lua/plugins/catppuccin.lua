return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "latte",
      background = {
        light = "latte",
        dark = "latte",
      },
      transparent_background = false,
      dim_inactive = {
        enabled = true,
        shade = "light",
        percentage = 0.15,
      },
      styles = {
        comments = { "italic" },
        conditionals = { "italic" },
        keywords = { "bold" },
        functions = { "bold" },
        types = { "bold", "italic" },
      },
      color_overrides = {
        latte = {
          base = "#fafafa",
          mantle = "#f0f0f2",
          crust = "#e6e6e9",
        },
      },
      highlight_overrides = {
        latte = function(colors)
          return {
            -- Stronger cursor line for light theme
            CursorLine = { bg = colors.mantle },
            CursorLineNr = { fg = colors.mauve, style = { "bold" } },
            -- Sharper line numbers
            LineNr = { fg = colors.overlay0 },
            -- Better visual selection contrast
            Visual = { bg = colors.blue, fg = colors.base },
            -- Nicer float/popup borders
            FloatBorder = { fg = colors.lavender },
            NormalFloat = { bg = colors.mantle },
            -- Better indent guides
            IblIndent = { fg = colors.surface0 },
            IblScope = { fg = colors.lavender },
            -- Statusline polish
            StatusLine = { bg = colors.mantle },
            -- Telescope
            TelescopeBorder = { fg = colors.lavender },
            TelescopePromptBorder = { fg = colors.mauve },
            TelescopePromptTitle = { fg = colors.mauve, style = { "bold" } },
            -- Neo-tree
            NeoTreeNormal = { bg = colors.mantle },
            NeoTreeNormalNC = { bg = colors.mantle },
            -- Which-key
            WhichKeyFloat = { bg = colors.mantle },
            -- Winbar / breadcrumbs
            WinBar = { bg = colors.base },
          }
        end,
      },
      integrations = {
        aerial = true,
        alpha = true,
        cmp = true,
        dashboard = true,
        flash = true,
        gitsigns = true,
        headlines = true,
        illuminate = true,
        indent_blankline = { enabled = true },
        leap = true,
        lsp_trouble = true,
        mason = true,
        markdown = true,
        mini = true,
        native_lsp = {
          enabled = true,
          underlines = {
            errors = { "undercurl" },
            hints = { "undercurl" },
            warnings = { "undercurl" },
            information = { "undercurl" },
          },
        },
        navic = { enabled = true, custom_bg = "lualine" },
        neotest = true,
        neotree = true,
        noice = true,
        notify = true,
        semantic_tokens = true,
        snacks = true,
        telescope = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
  },
}
