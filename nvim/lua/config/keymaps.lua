-- Additional keymaps (LazyVim provides most defaults)
local map = vim.keymap.set

local function copy_buffer_path(modifier, description)
  local buffer_name = vim.api.nvim_buf_get_name(0)
  if buffer_name == "" then
    vim.notify("Current buffer has no file path", vim.log.levels.WARN)
    return
  end

  local path = vim.fn.fnamemodify(buffer_name, modifier)
  vim.fn.setreg("+", path)
  vim.notify(description .. ": " .. path)
end

map("n", "<leader>yp", function()
  copy_buffer_path(":.", "Copied relative path")
end, { desc = "Copy relative file path" })

map("n", "<leader>yP", function()
  copy_buffer_path(":p", "Copied absolute path")
end, { desc = "Copy absolute file path" })

-- Better window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Stay in indent mode
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Move lines
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move line down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move line up" })
