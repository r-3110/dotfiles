---@module "lazy"
---@type LazyPluginSpec[]
return {
	{
		"makyinmars/herdr-context.nvim",
		cond = vim.env.HERDR_ENV == "1",
		lazy = true, -- keeps :checkhealth herdr-context discoverable before the first mapping
		keys = {
			{
				"<leader>ac",
				function()
					require("herdr-context").compose()
				end,
				mode = { "n", "v" },
				desc = "Compose Herdr Context",
			},
			{
				"<leader>ap",
				function()
					require("herdr-context").prompt()
				end,
				mode = { "n", "v" },
				desc = "Prompt Herdr with Code Context",
			},
			{
				"<leader>ay",
				function()
					require("herdr-context").reference()
				end,
				mode = { "n", "v" },
				desc = "Send Reference to Herdr Agent",
			},
			{
				"<leader>aY",
				function()
					require("herdr-context").send()
				end,
				mode = { "n", "v" },
				desc = "Send Context to Herdr Agent",
			},
			{
				"<leader>ad",
				function()
					require("herdr-context").diagnostics()
				end,
				mode = { "n", "v" },
				desc = "Send Diagnostics to Herdr Agent",
			},
			{
				"<leader>at",
				function()
					require("herdr-context").select_target()
				end,
				desc = "Select Herdr Agent",
			},
			{
				"<leader>aa",
				function()
					require("herdr-context").agents()
				end,
				desc = "Toggle Herdr Agents",
			},
			{
				"<leader>ar",
				function()
					require("herdr-context").refresh()
				end,
				desc = "Refresh Herdr Agents",
			},
		},
		opts = {},
	},
	{
		"ChmaraX/herdr-nvim",
		cond = vim.env.HERDR_ENV == "1",
		lazy = true,
		cmd = "Herdr",
		keys = {
			{ "<leader>anc", "<cmd>Herdr comment<cr>", mode = { "n", "x" }, desc = "Herdr: Add comment" },
			{ "<leader>anl", "<cmd>Herdr list<cr>", desc = "Herdr: List comments" },
			{ "<leader>ans", "<cmd>Herdr send<cr>", desc = "Herdr: Send comments" },
			{ "<leader>anS", "<cmd>Herdr submit<cr>", desc = "Herdr: Submit comments" },
		},
		opts = { keymaps = false },
	},
}
