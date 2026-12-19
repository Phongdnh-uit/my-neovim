local function pick_git_worktrees()
	local res = vim.system({ "git", "worktree", "list", "--porcelain" }, { text = true }):wait()
	if res.code ~= 0 then
		vim.notify("Not in a git repository", vim.log.levels.WARN)
		return
	end

	local cwd = vim.fs.normalize(vim.fn.getcwd())
	local items = {}
	local current = {}

	local function push_current()
		if not current.path or current.bare then
			current = {}
			return
		end
		local path = vim.fs.normalize(current.path)
		local branch = current.branch or (current.head and ("detached@" .. current.head:sub(1, 7))) or "detached"
		local is_current = (cwd == path) or vim.startswith(cwd, path .. "/")
		table.insert(items, {
			file = path,
			branch = branch,
			is_current = is_current,
			text = branch .. " " .. vim.fn.fnamemodify(path, ":~"),
		})
		current = {}
	end

	for line in (res.stdout .. "\n"):gmatch("([^\n]*)\n") do
		if line == "" then
			push_current()
		elseif vim.startswith(line, "worktree ") then
			current.path = line:sub(10)
		elseif vim.startswith(line, "HEAD ") then
			current.head = line:sub(6)
		elseif vim.startswith(line, "branch ") then
			current.branch = line:sub(8):gsub("^refs/heads/", "")
		elseif line == "bare" then
			current.bare = true
		end
	end

	if #items == 0 then
		vim.notify("No git worktrees found", vim.log.levels.INFO)
		return
	end

	Snacks.picker.pick({
		title = "Git Worktrees",
		items = items,
		format = function(item)
			return {
				{ item.is_current and "● " or "  ", item.is_current and "DiagnosticOk" or "Comment" },
				{ item.branch, "Function" },
				{ "  " .. vim.fn.fnamemodify(item.file, ":~"), "Comment" },
			}
		end,
		preview = function(ctx)
			Snacks.picker.preview.cmd({
				"sh",
				"-c",
				'git -C "$1" status -sb && echo "" && git -C "$1" log -n 10 --oneline --decorate --color=always',
				"--",
				ctx.item.file,
			}, ctx)
		end,
		confirm = function(picker, item)
			picker:close()
			if not item then
				return
			end
			local old_cwd = vim.fs.normalize(vim.fn.getcwd())
			local cur_file = vim.api.nvim_buf_get_name(0)
			vim.cmd.cd(vim.fn.fnameescape(item.file))
			vim.notify(
				string.format("Switched worktree: %s (%s)", item.branch, vim.fn.fnamemodify(item.file, ":~")),
				vim.log.levels.INFO
			)

			if cur_file ~= "" then
				local norm_cur = vim.fs.normalize(cur_file)
				if vim.startswith(norm_cur, old_cwd .. "/") then
					local rel = norm_cur:sub(#old_cwd + 2)
					local target = item.file .. "/" .. rel
					if vim.uv.fs_stat(target) then
						vim.cmd.edit(vim.fn.fnameescape(target))
						return
					end
				end
			end

			Snacks.picker.files({ cwd = item.file })
		end,
	})
end

return {
	-- ui components
	{ "MunifTanjim/nui.nvim", lazy = true },

	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			indent = { enabled = true },
			input = { enabled = true },
			notifier = { enabled = true },
			picker = { enabled = true },
			scope = { enabled = true },
			scroll = { enabled = false },
			statuscolumn = { enabled = false },
			terminal = {
				win = {
					position = "float",
					width = 0.85,
					height = 0.85,
					border = "rounded",
				},
			},
			toggle = { enabled = true },
			words = { enabled = true },
		},
		keys = {
			-- Pickers (matching previous Telescope keymaps)
			{
				"<leader>ff",
				function()
					Snacks.picker.files()
				end,
				desc = "Find Files",
			},
			{
				"<leader>fg",
				function()
					Snacks.picker.grep()
				end,
				desc = "Live Grep",
			},
			{
				"<leader>fb",
				function()
					Snacks.picker.buffers()
				end,
				desc = "Buffers",
			},
			{
				"<leader>ht",
				function()
					Snacks.picker.help()
				end,
				desc = "Help Tags",
			},
			{
				"<leader>gc",
				function()
					Snacks.picker.git_log()
				end,
				desc = "Git Commits",
			},
			{
				"<leader>gs",
				function()
					Snacks.picker.git_status()
				end,
				desc = "Git Status",
			},
			{
				"<leader>gw",
				pick_git_worktrees,
				desc = "Git Worktrees",
			},
			-- Terminal (thay FTerm.nvim)
			{
				"<leader>tt",
				function()
					Snacks.terminal.toggle()
				end,
				mode = { "n", "t" },
				desc = "[T]oggle [T]erminal",
			},
			{
				"<leader>lzg",
				function()
					Snacks.lazygit()
				end,
				desc = "LazyGit",
			},
			{
				"<leader>lzd",
				function()
					Snacks.terminal("lazydocker", { cmd = "lazydocker" })
				end,
				desc = "LazyDocker",
			},
		},
	},
}
