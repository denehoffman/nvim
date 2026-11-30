local function open_compile_output()
	local state = vim.b.vimtex
	local output = state and state.compiler and state.compiler.output
	if not output or vim.fn.filereadable(output) == 0 then
		vim.notify("No LaTeX compiler output yet", vim.log.levels.INFO)
		return
	end

	local source = vim.api.nvim_get_current_buf()
	vim.cmd("hide edit " .. vim.fn.fnameescape(output))
	vim.bo.bufhidden = "wipe"
	vim.bo.buflisted = false
	vim.bo.modifiable = false
	vim.bo.readonly = true
	vim.bo.autoread = true
	vim.cmd.normal({ "Gzb", bang = true })
	vim.keymap.set("n", "q", function()
		vim.cmd.buffer(source)
	end, { buffer = true, desc = "return to LaTeX source" })
end

return {
	{
		"lervag/vimtex",
		lazy = false,
		init = function()
			vim.g.vimtex_quickfix_mode = 0
			if vim.fn.executable("latexmk") == 0 and vim.fn.executable("tectonic") == 1 then
				vim.g.vimtex_compiler_method = "tectonic"
			else
				vim.g.vimtex_compiler_method = "latexmk"
			end

			if vim.fn.has("mac") == 1 then
				vim.g.vimtex_view_method = "skim"
			else
				vim.g.vimtex_view_method = "zathura_simple"
			end

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("dene_latex", { clear = true }),
				pattern = "tex",
				callback = function(args)
					vim.keymap.set("n", "<localleader>lo", open_compile_output, {
						buffer = args.buf,
						desc = "show compiler output in this window",
					})
					vim.keymap.set("n", "<localleader>lf", function()
						Snacks.picker("vimtex_toc")
					end, { buffer = args.buf, desc = "find LaTeX section, label, or frame" })
					vim.keymap.set("n", "<localleader>lp", function()
						if not Snacks.image.supports_terminal() then
							vim.notify("LaTeX hover preview needs a Kitty graphics terminal", vim.log.levels.WARN)
							return
						end
						local ok, parser = pcall(vim.treesitter.get_parser, args.buf, "latex")
						if not ok or not parser then
							vim.notify("LaTeX hover preview needs the latex Treesitter parser", vim.log.levels.WARN)
							return
						end
						Snacks.image.hover()
					end, { buffer = args.buf, desc = "preview equation or graphic" })
				end,
			})
		end,
	},
	{
		"folke/snacks.nvim",
		opts = function()
			-- Supplying image opts to setup would also enable automatic image rendering.
			require("snacks").config.image.resolve = function(file, src)
				local bufnr = vim.fn.bufnr(file)
				local state = bufnr >= 0 and vim.b[bufnr].vimtex
				if state and state.root and not vim.startswith(src, "/") and not src:find("://", 1, true) then
					local path = vim.fs.joinpath(state.root, src)
					if vim.fn.filereadable(path) == 1 then
						return path
					end
				end
			end
		end,
	},
	{
		"L3MON4D3/LuaSnip",
		config = function()
			local ls = require("luasnip")

			ls.config.set_config({ update_events = { "TextChanged", "TextChangedI" } })
			ls.add_snippets("tex", require("snippets.tex"), { key = "dene_latex" })
			vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave" }, {
				group = vim.api.nvim_create_augroup("dene_tex_snippet_cleanup", { clear = true }),
				callback = function(args)
					if vim.bo[args.buf].filetype == "tex" and not ls.session.jump_active then
						ls.unlink_current()
					end
				end,
			})
		end,
	},
}
