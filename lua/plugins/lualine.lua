return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-mini/mini.icons" },
	config = function()
		require("lualine").setup({
			options = {
				icons_enabled = true,
				theme = "ayu_mirage",
				disabled_filetypes = {},
				component_separators = { left = "", right = "" },
				section_separators = { right = "", left = "" },
			},
			sections = {
				lualine_a = {
					{
						"mode",
						icons_enabled = true,
						icon = " ",
						--   separator = { left = '', right = ''}
						padding = 1,
					},
				},

				lualine_b = {
					{
						"branch",
						icon = { "", color = { fg = "#FDAB9E" } },
					},
					{
						"diff",
						source = function()
							local summary = vim.b.minidiff_summary
							if not summary then
								return nil
							end
							return {
								added = summary.add,
								modified = summary.change,
								removed = summary.delete,
							}
						end,
						icon = { "", color = { fg = "#F5004F" } },
						colored = true,
					},
				},
				lualine_c = {
					{
						"diagnostics",
						symbols = { error = " ", warn = " ", info = " ", hint = " " },
					},
					{
						"lsp_status",
						icon = " ",
						ignore_lsp = {
							"null-ls",
						},
						color = { fg = "#ff9e64" },
					},
				},
				lualine_x = {
					{
						function()
							local reg = vim.fn.reg_recording()
							if reg == "" then
								return ""
							end
							return "󰑋 @" .. reg
						end,
						color = { fg = "#ff007c", gui = "bold" },
					},
					"encoding",
					"fileformat",
					"filetype",
				},
				lualine_y = {
					{ "progress", icon = { "", color = { fg = "#FFEB00" } } },
				},

				lualine_z = {
					{
						"location",
						icon = "",
					},
				},
			},
		})

		vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
			callback = function()
				require("lualine").refresh({ place = { "statusline" } })
			end,
		})
	end,
}
