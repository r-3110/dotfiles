--@see https://github.com/Shougo/goda-rogue.vim

---@type LazyPluginSpec
return {
	"Shougo/goda-rogue.vim",
	dependencies = { "Shougo/goda.vim" },
	cmd = "GodaRogue",
	vscode = false,
	config = function()
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "goda-rogue",
			callback = function(event)
				local function map(key, action)
					vim.keymap.set(
						"n",
						key,
						"<Cmd>call goda_rogue#" .. action .. "<CR>",
						{ buffer = event.buf, nowait = true }
					)
				end

				local directions = {
					h = "left",
					j = "down",
					k = "up",
					l = "right",
					y = "upleft",
					u = "upright",
					b = "downleft",
					n = "downright",
				}
				for key, direction in pairs(directions) do
					map(key, ("do('move', '%s')"):format(direction))
					map("g" .. key, ("do('turn', '%s')"):format(direction))
					map(key:upper(), ("do('dash', '%s')"):format(direction))
				end

				local actions = {
					["<Space>"] = "attack",
					t = "turn",
					["."] = "wait",
					[">"] = "stairs",
					i = "inventory",
					[";"] = "foot",
					[","] = "pickup",
					f = "shoot",
					x = "look",
					c = "catalog",
					e = "monsters",
					o = "order",
					m = "map",
					I = "items",
					v = "messages",
					X = "sights",
					M = "log",
				}
				for key, action in pairs(actions) do
					map(key, ("do('%s')"):format(action))
				end
				map(")", "do('map', '+')")
				map("(", "do('map', '-')")
				map("E", "zukan()")
				map("w", "memo()")
				map("W", "memo('all')")
				map("S", "suspend()")
				map("a", "bot_play()")
				map("p", "replay_pause()")
				map("]", "replay_step()")
				map("}", "replay_step(10)")
				map("G", "replay_step(-1)")
				map("+", "replay_speed('*2')")
				map("-", "replay_speed('/2')")
			end,
		})

		vim.api.nvim_create_user_command("GodaRogue", "call goda_rogue#start()", {})
	end,
}
