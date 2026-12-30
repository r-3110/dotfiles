--@see https://github.com/Shougo/goda-skk.vim

---@type LazyPluginSpec
return {
	"Shougo/goda-skk.vim",
	version = "v0.37.1",
	dependencies = {
		{ "Shougo/goda.vim", version = "v0.23.0" },
		{ "Shougo/goda-cmp.vim", version = "v0.12.1" },
		{ "Shougo/goda-cmp-ui-pum.vim", version = "v0.1.0" },
		"Shougo/pum.vim",
	},
	vscode = false,
	event = "VeryLazy",
	init = function()
		-- Home Manager が init.lua と lua/ を個別にリンクするため、実体の隣を参照する。
		local init = vim.fn.resolve(vim.fn.stdpath("config") .. "/init.lua")
		-- SKK と補完は同じプロセスで読みの状態を共有する。
		vim.g["goda_cmp#config_dir"] = vim.fn.fnamemodify(init, ":h") .. "/goda-skk"
		vim.g["goda_skk#binary"] = vim.fn.stdpath("cache") .. "/goda-cmp/goda-cmp"
	end,
	config = function()
		local binary = vim.g["goda_skk#binary"]
		if vim.fn.executable(binary) == 0 or vim.fn["goda#outdated"](binary) == 1 then
			-- autoload で cmp を登録してから共有バイナリをビルドする。
			vim.fn["goda_cmp#get_global"]()
			vim.fn["goda#rebuild"]("cmp")
		end
		vim.api.nvim_exec2(
			[[
			let g:goda_skk#completion_backend = #{
				\ visible: {-> pum#visible()},
				\ selected: {-> pum#complete_info().selected},
				\ confirm: {-> "\<Cmd>call pum#map#confirm()\<CR>"},
				\ cancel: {-> "\<Cmd>call pum#map#cancel()\<CR>"},
				\ close: {-> "\<Cmd>call pum#close()\<CR>"},
				\ }
	]],
			{}
		)
		vim.fn["goda_cmp#enable_cmdline"]()

		local keys = {
			["<C-n>"] = "insert_relative(1)",
			["<C-p>"] = "insert_relative(-1)",
			["<C-y>"] = "confirm()",
			["<C-e>"] = "cancel()",
			["<PageDown>"] = "insert_relative_page(1)",
			["<PageUp>"] = "insert_relative_page(-1)",
		}
		for key, action in pairs(keys) do
			vim.keymap.set({ "i", "c" }, key, function()
				if vim.fn["pum#visible"]() then
					return "<Cmd>call pum#map#" .. action .. "<CR>"
				end
				return key
			end, { expr = true })
		end

		vim.api.nvim_set_hl(0, "GodaSkkHenkan", { reverse = true })
		vim.api.nvim_set_hl(0, "GodaSkkHenkanSelect", { reverse = true, underline = true })

		local modes = { hira = "ひら", kata = "カタ", hankata = "半ｶﾀ", zenkaku = "全英", abbrev = "abbr" }
		vim.fn["goda_skk#state_popup#config"]({
			labels = {
				input = modes,
				["input:okurinasi"] = modes,
				["input:okuriari"] = modes,
				henkan = modes,
			},
		})
		vim.fn["goda_skk#state_popup#enable"]()
	end,
}
