return {
  -- Disable LazyVim's built-in dotnet LSP/tools (replaced by easy-dotnet)
  { "Hoffs/omnisharp-extended-lsp.nvim", enabled = false },

  -- easy-dotnet.nvim: Roslyn LSP, debugger, test runner, EF, NuGet
  {
    "GustavEikaas/easy-dotnet.nvim",
    ft = { "cs", "fsharp", "vb", "csproj", "fsproj", "sln" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "mfussenegger/nvim-dap",
    },
    config = function()
      -- Auto-install EasyDotnet CLI tool if missing
      if vim.fn.executable("dotnet") == 1 and vim.fn.executable("dotnet-easydotnet") == 0 then
        vim.notify("Installing EasyDotnet CLI tool...", vim.log.levels.INFO)
        vim.fn.jobstart("dotnet tool install -g EasyDotnet", {
          on_exit = function(_, code)
            if code == 0 then
              vim.notify("EasyDotnet installed successfully", vim.log.levels.INFO)
            else
              vim.notify("Failed to install EasyDotnet. Run manually: dotnet tool install -g EasyDotnet", vim.log.levels.WARN)
            end
          end,
        })
      end

      local dotnet = require("easy-dotnet")

      dotnet.setup({
        lsp = {
          enabled = true,
          preload_roslyn = true,
          roslynator_enabled = true,
          easy_dotnet_analyzer_enabled = true,
          auto_refresh_codelens = true,
        },
        debugger = {
          auto_register_dap = true,
          console = "integratedTerminal",
          apply_value_converters = true,
        },
        test_runner = {
          auto_start_testrunner = true,
          viewmode = "float",
          mappings = {
            run_test_from_buffer = { lhs = "<leader>r", desc = "run test from buffer" },
            debug_test_from_buffer = { lhs = "<leader>d", desc = "debug test from buffer" },
            debug_test = { lhs = "<leader>d", desc = "debug test" },
            run_all = { lhs = "<leader>R", desc = "run all tests" },
            run = { lhs = "<leader>r", desc = "run test" },
            peek_stacktrace = { lhs = "<leader>p", desc = "peek stacktrace" },
            go_to_file = { lhs = "g", desc = "go to file" },
            expand = { lhs = "o", desc = "expand" },
            expand_node = { lhs = "E", desc = "expand node" },
            collapse_all = { lhs = "W", desc = "collapse all" },
            close = { lhs = "q", desc = "close" },
            refresh_testrunner = { lhs = "<C-r>", desc = "refresh" },
          },
        },
        auto_bootstrap_namespace = {
          type = "block_scoped",
          enabled = true,
        },
        csproj_mappings = true,
        fsproj_mappings = true,
      })

      vim.keymap.set("n", "<leader>dr", function() dotnet.run_project() end, { desc = "Dotnet Run" })
      vim.keymap.set("n", "<leader>dt", function() dotnet.test() end, { desc = "Dotnet Test" })
      vim.keymap.set("n", "<leader>db", function() dotnet.build() end, { desc = "Dotnet Build" })
      vim.keymap.set("n", "<leader>dR", function() dotnet.restore() end, { desc = "Dotnet Restore" })
      vim.keymap.set("n", "<leader>ds", function() dotnet.secrets() end, { desc = "Dotnet Secrets" })
      vim.keymap.set("n", "<leader>do", function() dotnet.outdated() end, { desc = "Dotnet Outdated" })
    end,
  },

  -- .NET DAP attach configs (loaded early, independent of easy-dotnet ft trigger)
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")

      local function pick_dotnet_process()
        local output = vim.fn.system("ps aux")
        local candidates = {}
        for line in output:gmatch("[^\n]+") do
          local pid = line:match("^%S+%s+(%d+)")
          if pid and line:match("dotnet") then
            local cmd = line:match("%d+:%d+%S*%s+(.*)")
            table.insert(candidates, { pid = tonumber(pid), label = cmd or line })
          end
        end

        if #candidates == 0 then
          vim.notify("No dotnet processes found", vim.log.levels.WARN)
          return tonumber(vim.fn.input("Process ID: "))
        end

        if #candidates == 1 then
          vim.notify("Auto-selected: " .. candidates[1].label, vim.log.levels.INFO)
          return candidates[1].pid
        end

        local co = coroutine.running()
        vim.ui.select(candidates, {
          prompt = "Select .NET process:",
          format_item = function(item)
            return string.format("[%d] %s", item.pid, item.label)
          end,
        }, function(choice)
          if co then
            coroutine.resume(co, choice and choice.pid or nil)
          end
        end)
        return coroutine.yield()
      end

      for _, lang in ipairs({ "cs", "fsharp", "vb" }) do
        dap.configurations[lang] = dap.configurations[lang] or {}

        table.insert(dap.configurations[lang], {
          type = "coreclr",
          name = "Attach to .NET process",
          request = "attach",
          processId = pick_dotnet_process,
        })

        table.insert(dap.configurations[lang], {
          type = "coreclr",
          name = "Docker: Attach .NET (pipe)",
          request = "attach",
          processId = pick_dotnet_process,
          pipeTransport = {
            pipeCwd = "${workspaceFolder}",
            pipeProgram = "docker",
            pipeArgs = function()
              local handle = io.popen("docker ps --format '{{.Names}}' 2>/dev/null")
              local names = {}
              if handle then
                for line in handle:lines() do
                  table.insert(names, line)
                end
                handle:close()
              end

              local container
              if #names == 0 then
                container = vim.fn.input("Container name: ")
              elseif #names == 1 then
                container = names[1]
                vim.notify("Auto-selected container: " .. container, vim.log.levels.INFO)
              else
                local co = coroutine.running()
                vim.ui.select(names, { prompt = "Select Docker container:" }, function(choice)
                  if co then
                    coroutine.resume(co, choice)
                  end
                end)
                container = coroutine.yield()
              end
              return { "exec", "-i", container or "" }
            end,
            debuggerPath = "/usr/bin/netcoredbg",
          },
        })
      end
    end,
  },
}
