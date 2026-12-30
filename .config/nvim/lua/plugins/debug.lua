--@see https://github.com/Goose97/timber.nvim

---@type LazyPluginSpec
return {
	"Goose97/timber.nvim",
	version = "*", -- Use for stability; omit to use `main` branch for the latest features
	event = "VeryLazy",
	config = function()
		---@module "timber"
		local timber = require("timber")

		-- Timber.InitConfig にない log_watcher の型を補う。
		---@class TimberSetupOptions: Timber.InitConfig
		---@field log_watcher? Timber.Watcher.Config
		local opts = {}

		-- Timber 本体で @class と @param が連続し、EmmyLua が setup を設定テーブルと誤認する。
		---@diagnostic disable-next-line: call-non-callable
		timber.setup(opts)
	end,
}
