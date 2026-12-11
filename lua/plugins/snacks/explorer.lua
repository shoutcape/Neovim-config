return {
	"snacks.nvim",
	opts = {
		explorer = {
			replace_netrw = true, -- Replace netrw with the snacks explorer
			win = {
				list = {
					keys = {
						["<BS>"] = "explorer_up",
						["l"] = "",
						["h"] = "", -- close directory
						["a"] = "explorer_add",
						["d"] = "explorer_del",
						["r"] = "explorer_rename",
						["c"] = "explorer_copy",
						["m"] = "explorer_move",
					["o"] = "explorer_open", -- open with system application
						["P"] = "toggle_preview",
						["y"] = { "explorer_yank", mode = { "n", "x" } },
						["p"] = "explorer_paste",
						["u"] = "explorer_update",
						["<c-c>"] = "tcd",
						["<leader>/"] = "picker_grep",
						["<c-t>"] = "terminal",
						["."] = "explorer_focus",
						["I"] = "toggle_ignored",
						["H"] = "toggle_hidden",
						["Z"] = "explorer_close_all",
						["]g"] = "explorer_git_next",
						["[g"] = "explorer_git_prev",
						["]d"] = "explorer_diagnostic_next",
						["[d"] = "explorer_diagnostic_prev",
						["]w"] = "explorer_warn_next",
						["[w"] = "explorer_warn_prev",
						["]e"] = "explorer_error_next",
						["[e"] = "explorer_error_prev",
					},
				},
			},
		},
		picker = {
			sources = {
				explorer = {
          hidden = true,
          ignored = true,
					layout = {
						layout = { position = "right" },
						preview = { enabled = false, main = true },
						focus = "list",
					},
					actions = {
						open_in_obsidian = function(_, item)
							if not item or item.dir or not item.file or not item.file:lower():match("%.md$") then
								return
							end
							vim.fn.jobstart({ "open", "-a", "Obsidian", item.file })
						end,
					},
					win = {
						list = {
							keys = {
								["O"] = { "open_in_obsidian", desc = "Open Markdown in Obsidian" },
							},
						},
					},
				},
			},
		},
	},
}
