return {
  -- DAP: Docker attach configurations for Node/Bun, .NET, and Rust
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")

      -- ── Node/Bun Docker Attach ──────────────────────────────────
      -- Connects to Node.js/Bun running in Docker with --inspect=0.0.0.0:9229
      local js_filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact" }

      for _, language in ipairs(js_filetypes) do
        dap.configurations[language] = dap.configurations[language] or {}

        -- Docker attach via TCP (Node --inspect=0.0.0.0:9229 or Bun --inspect=0.0.0.0:6499)
        table.insert(dap.configurations[language], {
          type = "pwa-node",
          request = "attach",
          name = "Docker: Attach Node (9229)",
          address = "localhost",
          port = 9229,
          localRoot = "${workspaceFolder}",
          remoteRoot = "/app",
          sourceMaps = true,
          restart = true,
          skipFiles = {
            "<node_internals>/**",
            "node_modules/**",
          },
          resolveSourceMapLocations = {
            "${workspaceFolder}/**",
            "!**/node_modules/**",
          },
        })

        table.insert(dap.configurations[language], {
          type = "pwa-node",
          request = "attach",
          name = "Docker: Attach Bun (6499)",
          address = "localhost",
          port = 6499,
          localRoot = "${workspaceFolder}",
          remoteRoot = "/app",
          sourceMaps = true,
          restart = true,
          skipFiles = {
            "<node_internals>/**",
            "node_modules/**",
          },
          resolveSourceMapLocations = {
            "${workspaceFolder}/**",
            "!**/node_modules/**",
          },
        })

        table.insert(dap.configurations[language], {
          type = "pwa-node",
          request = "attach",
          name = "Docker: Attach (custom port)",
          address = function()
            return vim.fn.input("Host: ", "localhost")
          end,
          port = function()
            return tonumber(vim.fn.input("Port: ", "9229"))
          end,
          localRoot = "${workspaceFolder}",
          remoteRoot = function()
            return vim.fn.input("Remote root: ", "/app")
          end,
          sourceMaps = true,
          restart = true,
          skipFiles = {
            "<node_internals>/**",
            "node_modules/**",
          },
          resolveSourceMapLocations = {
            "${workspaceFolder}/**",
            "!**/node_modules/**",
          },
        })
      end

      -- ── Rust Docker Attach ──────────────────────────────────────
      -- Attaches codelldb to a Rust binary running in Docker
      dap.configurations.rust = dap.configurations.rust or {}

      table.insert(dap.configurations.rust, {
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
