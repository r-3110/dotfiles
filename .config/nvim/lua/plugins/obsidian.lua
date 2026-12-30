--@see https://github.com/epwalsh/obsidian.nvim

local enabled = vim.env.USE_OBSIDIAN ~= nil

---@type LazyPluginSpec
return {
	"epwalsh/obsidian.nvim",
	version = "*", -- recommended, use latest release instead of latest commit
	enabled = enabled,
	lazy = true,
	ft = "markdown",
	cmd = { "ObsidianSearch", "ObsidianDailies" },
	-- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
	-- event = {
	--   -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
	--   -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/*.md"
	--   -- refer to `:h file-pattern` for more examples
	--   "BufReadPre path/to/my-vault/*.md",
	--   "BufNewFile path/to/my-vault/*.md",
	-- },
	dependencies = {
		-- Required.
		"nvim-lua/plenary.nvim",

		-- see below for full list of optional dependencies 👇
	},
	---@module "obsidian"
	-- USE_OBSIDIAN が未設定の環境では型定義が未インストール。
	---@diagnostic disable-next-line: type-not-found
	---@type obsidian.config.ClientOpts
	---@diagnostic disable: missing-fields
	opts = {
		workspaces = {
			{
				name = "work",
				path = "$HOME/Documents/Obsidian Vault/",
			},
		},

		-- see below for full list of options 👇
	},
}
