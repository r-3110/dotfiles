--@see https://cmp.saghen.dev/

local function skk_converting()
	if not vim.g["goda_skk#enabled"] then
		return false
	end

	-- Goda SKK が実行時に追加する g:goda_skk#state は vim.g の型定義にないため、未初期化の nil も含めて明示する。
	---@type {["goda_skk#state"]: {phase: string}?}
	local globals = vim.g
	local state = globals["goda_skk#state"]
	local phase = state and state.phase
	return phase == "input:okurinasi" or phase == "input:okuriari" or phase == "henkan"
end

---@module "lazy"
---@type LazyPluginSpec
return {
	"saghen/blink.cmp",
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = {
		"alexandre-abrioux/blink-cmp-npm.nvim",
		"junkblocker/blink-cmp-wezterm",
		"moyiz/blink-emoji.nvim",
		{
			"L3MON4D3/LuaSnip",
			dependencies = { "rafamadriz/friendly-snippets" },
			version = "v2.*",
			build = "make install_jsregexp",
			config = function()
				require("luasnip.loaders.from_vscode").lazy_load()
				require("luasnip.loaders.from_lua").load({ paths = { "~/dotfiles/.config/nvim/snippet" } })
			end,
		},
		-- ... Other dependencies
	},
	---@module "blink.cmp"
	---@type blink.cmp.Config
	opts = {
		enabled = function()
			return not skk_converting()
		end,
		cmdline = {
			sources = function()
				return skk_converting() and {} or { "buffer", "cmdline" }
			end,
		},
		sources = {
			default = { "npm", "wezterm", "lazydev", "emoji", "lsp", "path", "buffer" },
			providers = {
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					-- make lazydev completions top priority (see `:h blink.cmp`)
					score_offset = 100,
				},
				npm = {
					name = "npm",
					module = "blink-cmp-npm",
					async = true,
					-- optional - make blink-cmp-npm completions top priority (see `:h blink.cmp`)
					score_offset = 100,
					-- optional - blink-cmp-npm config
					---@module "blink-cmp-npm"
					---@type blink-cmp-npm.Options
					--- @diagnostic disable-next-line: missing-fields
					opts = {
						ignore = {},
						only_semantic_versions = true,
						only_latest_version = false,
					},
				},
				wezterm = {
					module = "blink-cmp-wezterm",
					name = "wezterm",
					-- default options
					opts = {
						all_panes = false,
						capture_history = false,
						-- only suggest completions from `wezterm` if the `trigger_chars` are
						-- used
						triggered_only = false,
						trigger_chars = { "." },
					},
				},
				emoji = {
					module = "blink-emoji",
					name = "Emoji",
					score_offset = 15, -- Tune by preference
					opts = {
						insert = true, -- Insert emoji (default) or complete its name
						---@type string|table|fun():table
						trigger = function()
							return { ":" }
						end,
					},
					should_show_items = function()
						return vim.tbl_contains(
							-- Enable emoji completion only for git commits and markdown.
							-- By default, enabled for all file-types.
							{ "gitcommit", "markdown" },
							vim.o.filetype
						)
					end,
				},
			},
		},
		snippets = {
			preset = "luasnip",
		},
		keymap = {
			["<Tab>"] = {
				"snippet_forward",
				function() -- sidekick next edit suggestion
					---@module "sidekick"
					local sidekick = require("sidekick")
					return sidekick.nes_jump_or_apply()
				end,
				"fallback",
			},
		},
	},
}
