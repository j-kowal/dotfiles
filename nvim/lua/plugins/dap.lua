return {
  -- DAP attach helpers for Node/Bun and Rust.
  {
    "mfussenegger/nvim-dap",
    keys = {
      {
        "<leader>dD",
        function()
          require("dap").disconnect({ terminateDebuggee = false })
        end,
        desc = "Disconnect (Keep Debuggee)",
      },
    },
    opts = function()
      local dap = require("dap")

      if not dap._aidn_safe_js_attach_disconnect then
        dap._aidn_safe_js_attach_disconnect = true

        local dap_disconnect = dap.disconnect
        local dap_terminate = dap.terminate

        local function is_js_attach_session()
          local session = dap.session()
          local config = session and session.config
          return config and config.type == "pwa-node" and config.request == "attach"
        end

        local function detach_js_attach(opts, cb)
          opts = type(opts) == "table" and opts or {}
          opts = vim.tbl_extend("force", { terminateDebuggee = false }, opts or {})
          dap_disconnect(opts, function(...)
            dap.close()
            if cb then
              cb(...)
            end
          end)
        end

        dap.disconnect = function(opts, cb)
          if is_js_attach_session() then
            return detach_js_attach(opts, cb)
          end

          return dap_disconnect(opts, cb)
        end

        dap.terminate = function(opts, disconnect_opts, cb)
          if is_js_attach_session() then
            local disconnect_args = disconnect_opts or (type(opts) == "table" and opts.disconnect_args) or nil
            local on_done = cb or (type(opts) == "table" and opts.on_done) or nil
            return detach_js_attach(disconnect_args, on_done)
          end

          return dap_terminate(opts, disconnect_opts, cb)
        end
      end

      -- ── Node/Bun Docker Attach ──────────────────────────────────
      -- Connects to Node.js/Bun running in Docker with --inspect=0.0.0.0:9229
      local js_filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact" }

      local function upsert_dap_config(language, config)
        dap.configurations[language] = dap.configurations[language] or {}
        dap.configurations[language] = vim.tbl_filter(function(existing)
          return existing.name ~= config.name
        end, dap.configurations[language])

        table.insert(dap.configurations[language], config)
      end

      local function js_project_root()
        local file = vim.api.nvim_buf_get_name(0)
        local start = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()

        return vim.fs.root(start, { "package.json", "tsconfig.json", "jsconfig.json" }) or vim.fn.getcwd()
      end

      for _, language in ipairs(js_filetypes) do
        -- Docker attach via TCP (Node --inspect=0.0.0.0:9229 or Bun --inspect=0.0.0.0:6499)
        upsert_dap_config(language, {
          type = "pwa-node",
          request = "attach",
          name = "Docker: Attach Node (9229)",
          address = "localhost",
          port = 9229,
          localRoot = "${workspaceFolder}",
          remoteRoot = "/app",
          sourceMaps = true,
          skipFiles = {
            "<node_internals>/**",
            "node_modules/**",
          },
          resolveSourceMapLocations = {
            "${workspaceFolder}/**",
            "!**/node_modules/**",
          },
        })

        upsert_dap_config(language, {
          type = "pwa-node",
          request = "attach",
          name = "Docker: Attach Bun (6499)",
          address = "localhost",
          port = 6499,
          localRoot = "${workspaceFolder}",
          remoteRoot = "/app",
          sourceMaps = true,
          skipFiles = {
            "<node_internals>/**",
            "node_modules/**",
          },
          resolveSourceMapLocations = {
            "${workspaceFolder}/**",
            "!**/node_modules/**",
          },
        })

        upsert_dap_config(language, {
          type = "pwa-node",
          request = "attach",
          name = "Attach Node/Bun (custom port)",
          cwd = js_project_root,
          address = function()
            return vim.fn.input("Host: ", "localhost")
          end,
          port = function()
            return tonumber(vim.fn.input("Port: ", "9222"))
          end,
          localRoot = js_project_root,
          remoteRoot = function()
            return vim.fn.input("Remote root: ", js_project_root())
          end,
          sourceMaps = true,
          outFiles = function()
            local root = js_project_root()
            return {
              root .. "/build/**/*.js",
              root .. "/dist/**/*.js",
            }
          end,
          skipFiles = {
            "<node_internals>/**",
            "node_modules/**",
          },
          resolveSourceMapLocations = function()
            return {
              js_project_root() .. "/**",
              "!**/node_modules/**",
            }
          end,
        })
      end

      -- ── Rust Docker Attach ──────────────────────────────────────
      -- Attaches codelldb to a Rust binary running in Docker
      upsert_dap_config("rust", {
        type = "codelldb",
        request = "attach",
        name = "Docker: Attach Rust (codelldb)",
        pid = function()
          return tonumber(vim.fn.input("PID (from docker exec): "))
        end,
        program = function()
          return vim.fn.input("Path to binary: ", vim.fn.getcwd() .. "/target/debug/")
        end,
        sourceMap = {
          ["/app"] = "${workspaceFolder}",
        },
      })
    end,
  },
}
