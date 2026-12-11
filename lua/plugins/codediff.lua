return {
	"esmuellert/codediff.nvim",
	cmd = "CodeDiff",
	keys = {
		{
			"<leader>dv",
			function()
				vim.cmd("CodeDiff")
			end,
			desc = "Toggle CodeDiff view",
		},
	},
	opts = {
		diff = {
			layout = "side_by_side",
			compact_context_lines = 8,
		},
		explorer = {
			width = 50,
			position = "left",
			view_mode = "tree",
		},
	},
}
