local function pio_root()
	local start = vim.fn.bufname("%") ~= "" and vim.fs.dirname(vim.fn.bufname("%")) or vim.fn.getcwd()
	local path = vim.fs.find("platformio.ini", { upward = true, limit = 1, path = start })
	return path[1] and vim.fs.dirname(path[1]) or vim.fn.getcwd()
end

local function ensure_normal_win()
	if vim.fn.win_gettype(0) ~= "popup" then
		return
	end
	for i = 1, vim.fn.winnr("$") do
		local w = vim.fn.win_getid(i)
		if vim.fn.win_gettype(w) ~= "popup" then
			vim.api.nvim_set_current_win(w)
			return
		end
	end
	vim.cmd("botright new")
end

local terms = {}

local function pio_term(cmd, close_on_exit)
	if not terms[cmd] then
		terms[cmd] = require("toggleterm.terminal").Terminal:new({
			cmd = cmd,
			close_on_exit = close_on_exit,
			dir = pio_root(),
			direction = "horizontal",
		})
	end
	return terms[cmd]
end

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
					ensure_normal_win()
					pio_term("pio run --target upload", true):toggle()
				end,
				desc = "PlatformIO: Upload",
			},
			{
				"<leader>pb",
				function()
					ensure_normal_win()
					pio_term("pio run && pio run -t compiledb", true):toggle()
				end,
				desc = "PlatformIO: Build",
			},
			{
				"<leader>pm",
				function()
					ensure_normal_win()
					pio_term("pio device monitor", true):toggle()
				end,
				desc = "PlatformIO: Serial Monitor",
			},
			{
				"<leader>pc",
				function()
					ensure_normal_win()
					pio_term("pio run --target clean", true):toggle()
				end,
				desc = "PlatformIO: Clean",
			},
			{
				"<leader>pi",
				function()
					ensure_normal_win()
					pio_term("pio init", true):toggle()
				end,
				desc = "PlatformIO: Init ESP32 project",
			},
			{
				"<leader>pl",
				function()
					ensure_normal_win()
					pio_term("pio pkg install", true):toggle()
				end,
				desc = "PlatformIO: Install libraries",
			},
			{
				"<leader>pd",
				function()
					ensure_normal_win()
					pio_term("pio device list", false):toggle()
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
						"--compile-commands-dir=.",
					},
					filetypes = { "c", "cpp", "objc", "objcpp" },
				},
			},
		},
	},
}
