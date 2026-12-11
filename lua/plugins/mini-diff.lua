return {
	-- Fork vì `view.overlay_style` (overlay kiểu git diff) chưa merge vào
	-- nvim-mini/mini.diff. Kiểm tra lại upstream rồi quay về repo chính khi có.
	"craftzdog/mini.diff",
	branch = "feat/grouping",
	event = "VeryLazy",
	keys = {
		{
			"<leader>gd",
			function()
				require("mini.diff").toggle_overlay(0)
			end,
			desc = "Toggle diff overlay",
		},
	},
	opts = {
		view = {
			style = "sign",
			signs = {
				add = "▎",
				change = "▎",
				delete = "",
			},
		},
		mappings = {
			apply = "",
			reset = "",
			textobject = "ih",
			goto_first = "[C",
			goto_prev = "[c",
			goto_next = "]c",
			goto_last = "]C",
		},
	},
}
