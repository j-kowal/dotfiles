-- Autocmds (LazyVim provides many defaults)
local autocmd = vim.api.nvim_create_autocmd

-- Disable auto-opening neo-tree on VimEnter (prevents duplicate file explorers)
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    -- Close any neo-tree windows that open automatically
    vim.schedule(function()
      pcall(vim.cmd, "Neotree close")
    end)
  end,
})

-- Highlight on yank
autocmd("TextYankPost", {
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})

-- Resize splits on window resize
autocmd("VimResized", {
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})
