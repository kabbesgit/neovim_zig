return {
  -- Ensure Zig tooling is available via Mason
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "zls", "codelldb" })
    end,
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "codelldb" })
    end,
  },

  -- LSP + formatting
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        zls = {
          settings = {
            zls = {
              enable_autofix = true,
              enable_inlay_hints = true,
            },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.zig = { "zigfmt" }
    end,
  },

  -- DAP configuration for Zig using codelldb
  {
    "mfussenegger/nvim-dap",
    opts = function(_, opts)
      opts.configurations = opts.configurations or {}
      opts.configurations.zig = {
        {
          type = "codelldb",
          request = "launch",
          name = "Debug (zig-out/bin executable)",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/zig-out/bin/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
      }
    end,
  },

  -- Helper mappings to build/run/test Zig projects quickly
  {
    "LazyVim/LazyVim",
    init = function()
      local function run_zig(cmd_builder)
        return function()
          local cmd = cmd_builder()
          local title = table.concat(cmd, " ")
          local lines = {}
          vim.notify("Running " .. title, vim.log.levels.INFO, { title = "Zig" })
          vim.fn.jobstart(cmd, {
            stdout_buffered = true,
            stderr_buffered = true,
            on_stdout = function(_, data)
              if not data then
                return
              end
              for _, line in ipairs(data) do
                if line ~= "" then
                  table.insert(lines, line)
                end
              end
            end,
            on_stderr = function(_, data)
              if not data then
                return
              end
              for _, line in ipairs(data) do
                if line ~= "" then
                  table.insert(lines, line)
                end
              end
            end,
            on_exit = function(_, code)
              if #lines > 0 then
                vim.fn.setqflist({}, " ", { title = title, lines = lines })
                vim.cmd("copen")
              end
              local level = code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
              vim.notify(
                title .. (code == 0 and " succeeded" or " failed (" .. code .. ")"),
                level,
                { title = "Zig" }
              )
            end,
          })
        end
      end

      local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { desc = desc })
      end

      map("<leader>zb", run_zig(function()
        return { "zig", "build" }
      end), "Zig build")

      map("<leader>zr", run_zig(function()
        return { "zig", "build", "run" }
      end), "Zig build & run")

      map("<leader>zt", run_zig(function()
        return { "zig", "build", "test" }
      end), "Zig tests (build.zig)")

      map("<leader>zf", run_zig(function()
        local buf = vim.api.nvim_buf_get_name(0)
        return buf ~= "" and { "zig", "test", buf } or { "zig", "test", "." }
      end), "Zig test current file")
    end,
  },
}
