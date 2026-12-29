--@see https://github.com/airRnot1106/goda-ks.vim
--@see https://github.com/airRnot1106/goda-fm.vim

---@type LazyPluginSpec[]
return {
	-- searchやcommand時の遅延読み込みだと動作が遅くなるため、起動時に読み込む
	{
		"airRnot1106/goda-ks.vim",
		dependencies = { "Shougo/goda.vim" },
		build = "go build -o bin/goda-ks .",
	},
	{
		"lambdalisue/kensaku-search.vim",
		dependencies = { "airRnot1106/goda-ks.vim" },
		keys = {
			{ "/", mode = "n" },
		},
		config = function()
			vim.api.nvim_set_keymap(
				"c",
				"<CR>",
				"<Plug>(kensaku-search-replace)<CR>",
				{ noremap = true, silent = true }
			)
		end,
	},
	{
		"lambdalisue/kensaku-command.vim",
		dependencies = { "airRnot1106/goda-ks.vim" },
		event = "CmdlineEnter",
	},
	{
		"airRnot1106/goda-fm.vim",
		dependencies = { "Shougo/goda.vim", "airRnot1106/goda-ks.vim" },
		build = "go build -o bin/goda-fm .",
		event = "VeryLazy",
		keys = {
			{
				"<C-j>",
				"<Cmd>FuzzyMotion<CR>",
				desc = "Fuzzy Motion",
			},
		},
		init = function()
			vim.g.fuzzy_motion_matchers = { "fzf", "kensaku" }
		end,
	},
}
