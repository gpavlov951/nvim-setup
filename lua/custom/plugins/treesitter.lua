-- nvim-treesitter `main` branch (rewrite, nvim 0.12+, needs tree-sitter CLI).
-- Highlighting/indent now come from Neovim core, enabled per FileType below.
local parsers = {
	"bash",
	"c",
	"diff",
	"html",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"vim",
	"vimdoc",
	"typescript",
	"tsx",
	"javascript",
}

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false, -- main branch does not support lazy-loading
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		ts.install(parsers)

		local function enable(buf, lang)
			if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
				return
			end
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("custom-treesitter", { clear = true }),
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match)
				if not lang then
					return
				end
				if vim.treesitter.language.add(lang) then
					enable(args.buf, lang)
				elseif vim.tbl_contains(ts.get_available(), lang) then
					-- auto_install equivalent
					ts.install(lang):await(function()
						vim.schedule(function()
							enable(args.buf, lang)
						end)
					end)
				end
			end,
		})
	end,
}
