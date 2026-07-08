local custom_netcoredbg_dir = vim.fn.expand("~/.local/share/netcoredbg/3.2.0-1092-osx-arm64")
local custom_netcoredbg_path = custom_netcoredbg_dir .. "/netcoredbg"
local dotnet_attach_adapter = "netcoredbg-attach"
local dotnet_attach_name = "Attach to .NET process"
local dotnet_filetypes = { "cs", "fsharp", "vb" }

local function is_executable(path)
  return path and path ~= "" and vim.fn.executable(path) == 1
end

local function netcoredbg_path()
  if is_executable(custom_netcoredbg_path) then
    return custom_netcoredbg_path
  end

  if is_executable(vim.env.NETCOREDBG_PATH) then
    return vim.env.NETCOREDBG_PATH
  end

  local mason_path = vim.fn.stdpath("data") .. "/mason/bin/netcoredbg"
  if is_executable(mason_path) then
    return mason_path
  end

  local path_netcoredbg = vim.fn.exepath("netcoredbg")
  if is_executable(path_netcoredbg) then
    return path_netcoredbg
  end

  return mason_path
end

local function dotnet_app_path(command)
  command = (command or ""):gsub("\\", "/")

  return command:match("(/[^%s]+/bin/Debug/net[^/%s]+/[^%s]+%.dll)")
    or command:match("(/[^%s]+/bin/Release/net[^/%s]+/[^%s]+%.dll)")
    or command:match("(/[^%s]+/bin/Debug/net[^/%s]+/[^%s]+)")
    or command:match("(/[^%s]+/bin/Release/net[^/%s]+/[^%s]+)")
end

local function dotnet_app_name(command)
  local path = dotnet_app_path(command)
  if not path then
    return nil
  end

  return vim.fs.basename(path):gsub("%.dll$", "")
end

local function pick_dotnet_app_process()
  local dap = require("dap")
  local utils = require("dap.utils")
  local opts = {
    prompt = "Select .NET app process: ",
    filter = function(proc)
      return dotnet_app_path(proc.name) ~= nil
    end,
    label = function(proc)
      return string.format("[%d] %s - %s", proc.pid, dotnet_app_name(proc.name) or proc.name, proc.name)
    end,
  }

  local candidates = utils.get_processes({ filter = opts.filter })
  if #candidates == 0 then
    vim.notify("No .NET app processes found under bin/Debug or bin/Release", vim.log.levels.WARN)
    return dap.ABORT
  end

  return utils.pick_process(opts)
end

local function dotnet_attach_config()
  return {
    type = dotnet_attach_adapter,
    name = dotnet_attach_name,
    request = "attach",
    processId = pick_dotnet_app_process,
    stopAtEntry = false,
    justMyCode = false,
    requireExactSource = false,
  }
end

local function dotnet_attach_enabled()
  return is_executable(custom_netcoredbg_path)
end

local function is_dotnet_attach_config(config)
  return config
    and (config.type == dotnet_attach_adapter or config.type == "coreclr")
    and config.request == "attach"
    and config.name == dotnet_attach_name
end

local function current_dotnet_attach_session()
  local dap = require("dap")
  local session = dap.session()
  local config = session and session.config

  if session and is_dotnet_attach_config(config) then
    return dap, session
  end

  return dap, nil
end

local function dotnet_stopped_thread_id(session)
  if session.stopped_thread_id then
    return session.stopped_thread_id
  end

  for _, thread in pairs(session.threads or {}) do
    if thread.stopped then
      return thread.id
    end
  end

  return nil
end

local function dotnet_detach_session(session, cb)
  local dap = require("dap")
  local disconnect_args = {
    restart = false,
    terminateDebuggee = false,
    suspendDebuggee = false,
  }
  local detached = false

  local function disconnect_now()
    if detached then
      return
    end
    detached = true

    session:disconnect(disconnect_args, function(...)
      dap.close()
      if cb then
        cb(...)
      end
    end)
  end

  local thread_id = dotnet_stopped_thread_id(session)
  if not thread_id then
    disconnect_now()
    return
  end

  local continued = false
  local function after_continue(err)
    if continued then
      return
    end
    continued = true

    if err then
      vim.schedule(function()
        vim.notify("Continuing before .NET detach failed; detaching anyway", vim.log.levels.WARN)
      end)
    end

    vim.defer_fn(disconnect_now, 100)
  end

  local ok, request_err = pcall(function()
    session:request("continue", { threadId = thread_id, singleThread = false }, after_continue)
  end)

  if ok then
    vim.defer_fn(function()
      after_continue({ message = "continue timed out before detach" })
    end, 500)
  else
    vim.notify("Continuing before .NET detach failed; detaching anyway: " .. tostring(request_err), vim.log.levels.WARN)
    disconnect_now()
  end
end

local function dotnet_safe_detach(cb)
  local dap, session = current_dotnet_attach_session()
  if not session then
    vim.notify("No active .NET attach session", vim.log.levels.INFO)
    return
  end

  dotnet_detach_session(session, cb)
end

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
          bin_path = netcoredbg_path(),
          engine = "netcoredbg",
          console = "integratedTerminal",
          apply_value_converters = true,
        },
        test_runner = {
          auto_start_testrunner = true,
          viewmode = "float",
          mappings = {
            run_test_from_buffer = { lhs = "<leader>r", desc = "run test from buffer" },
            debug_test_from_buffer = { lhs = "<leader>nd", desc = "debug test from buffer" },
            debug_test = { lhs = "<leader>nd", desc = "debug test" },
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

      vim.keymap.set("n", "<leader>nr", function() dotnet.run_project() end, { desc = "Dotnet Run" })
      vim.keymap.set("n", "<leader>nt", function() dotnet.test() end, { desc = "Dotnet Test" })
      vim.keymap.set("n", "<leader>nb", function() dotnet.build() end, { desc = "Dotnet Build" })
      vim.keymap.set("n", "<leader>nR", function() dotnet.restore() end, { desc = "Dotnet Restore" })
      vim.keymap.set("n", "<leader>ns", function() dotnet.secrets() end, { desc = "Dotnet Secrets" })
      vim.keymap.set("n", "<leader>no", function() dotnet.outdated() end, { desc = "Dotnet Outdated" })
    end,
  },

  -- Standalone .NET attach, separate from easy-dotnet's run/debug lifecycle.
  {
    "mfussenegger/nvim-dap",
    keys = {
      {
        "<leader>na",
        function()
          if not dotnet_attach_enabled() then
            vim.notify("netcoredbg not found at: " .. custom_netcoredbg_path, vim.log.levels.ERROR)
            return
          end

          require("dap").run(dotnet_attach_config())
        end,
        desc = "Dotnet Attach Process",
      },
      {
        "<leader>nD",
        dotnet_safe_detach,
        desc = "Dotnet Safe Detach",
      },
    },
    opts = function()
      local dap = require("dap")

      dap.adapters[dotnet_attach_adapter] = {
        type = "executable",
        command = netcoredbg_path(),
        args = {
          "--interpreter=vscode",
          "--engineLogging=" .. vim.fn.stdpath("cache") .. "/netcoredbg-engine.log",
        },
        options = {
          detached = false,
        },
      }

      if not dap._dotnet_attach_patched then
        dap._dotnet_attach_patched = true

        local dap_disconnect = dap.disconnect
        local dap_terminate = dap.terminate

        local function detach_dotnet_attach(opts, cb)
          local _, session = current_dotnet_attach_session()
          if not session then
            return dap_disconnect(opts, cb)
          end

          return dotnet_detach_session(session, cb)
        end

        dap.disconnect = function(opts, cb)
          local _, session = current_dotnet_attach_session()
          if session then
            return detach_dotnet_attach(opts, cb)
          end

          return dap_disconnect(opts, cb)
        end

        dap.terminate = function(opts, disconnect_opts, cb)
          local _, session = current_dotnet_attach_session()
          if session then
            local disconnect_args = disconnect_opts or (type(opts) == "table" and opts.disconnect_args) or nil
            local on_done = cb or (type(opts) == "table" and opts.on_done) or nil
            return detach_dotnet_attach(disconnect_args, on_done)
          end

          return dap_terminate(opts, disconnect_opts, cb)
        end
      end

      for _, lang in ipairs(dotnet_filetypes) do
        dap.configurations[lang] = dap.configurations[lang] or {}
        dap.configurations[lang] = vim.tbl_filter(function(config)
          return not (
            (config.type == "coreclr" or config.type == dotnet_attach_adapter)
            and config.name == dotnet_attach_name
          )
        end, dap.configurations[lang])

        if dotnet_attach_enabled() then
          table.insert(dap.configurations[lang], dotnet_attach_config())
        end
      end
    end,
  },
}
