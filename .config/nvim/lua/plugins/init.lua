-- since this is just an example spec, don't actually load anything here and return an empty spec
-- stylua: ignore
-- if true then return {} end

-- every spec file under the "plugins" directory will be loaded automatically by lazy.nvim
--
-- In your plugin files, you can:
-- * add extra plugins
-- * disable/enabled LazyVim plugins
-- * override the configuration of LazyVim plugins
return {
	-- the opts function can also be used to change the default opts:
	---@module "lazy"
	---@type LazyPluginSpec
	{
		"nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons", "AndreM222/copilot-lualine" },
		event = "VeryLazy",
		opts = function(_, opts)
      local icons = LazyVim.config.icons
      ---@module "snacks"
      local snacks = require("snacks")

      table.insert(opts.sections.lualine_b, 2, {
        function()
          return require("utils.jj").location()
        end,
      })

      opts.sections.lualine_c = {
        "filename",
        {
          "diagnostics",
          sources = { "nvim_diagnostic" },
          symbols = {
            error = icons.diagnostics.Error,
            warn = icons.diagnostics.Warn,
            info = icons.diagnostics.Info,
            hint = icons.diagnostics.Hint,
          },
          diagnostics_color = {
            error = { fg = snacks.util.color("DiagnosticError") },
            warn = { fg = snacks.util.color("DiagnosticWarn") },
            info = { fg = snacks.util.color("DiagnosticInfo") },
            hint = { fg = snacks.util.color("DiagnosticHint") },
          },
        },
        "overseer"
      }

      opts.sections.lualine_x = {
        snacks.profiler.status(),
        -- NoiceStatus の get / has を EmmyLua が認識できない。
         -- stylua: ignore
        {
          ---@diagnostic disable-next-line: undefined-field
          function() return require("noice").api.status.command.get() end,
          ---@diagnostic disable-next-line: undefined-field
          cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
          color = function() return { fg = snacks.util.color("Statement") } end,
        },
        -- stylua: ignore
        {
          ---@diagnostic disable-next-line: undefined-field
          function() return require("noice").api.status.mode.get() end,
          ---@diagnostic disable-next-line: undefined-field
          cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
          color = function() return { fg = snacks.util.color("Constant") } end,
        },
        -- stylua: ignore
        {
          function() return "  " .. require("dap").status() end,
          cond = function() return package.loaded["dap"] and require("dap").status() ~= "" end,
          color = function() return { fg = snacks.util.color("Debug") } end,
        },
        -- stylua: ignore
        {
          require("lazy.status").updates,
          cond = require("lazy.status").has_updates,
          color = function() return { fg = snacks.util.color("Special") } end,
        },
        {
          "diff",
          symbols = {
            added = icons.git.added,
            modified = icons.git.modified,
            removed = icons.git.removed,
          },
          source = function()
            local gitsigns = vim.b.gitsigns_status_dict
            if gitsigns then
              return {
                added = gitsigns.added,
                modified = gitsigns.changed,
                removed = gitsigns.removed,
              }
            end
          end,
        },
        "fileformat",
        {
          "filetype",
           icon_only = true,
        },
        {
          "lsp_status",
          show_name = false
        },
        "copilot"
      }

      opts.sections.lualine_z = {
        function()
          return " " .. os.date("%R")
        end,
      }

      return opts
		end,
	},
}
