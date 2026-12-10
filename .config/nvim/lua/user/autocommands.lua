vim.cmd([[
  augroup _general_settings
    autocmd!
    "Close quickfix windows, help windows and man pages etc. with q"
    " autocmd FileType qf,help,man,lspinfo nnoremap <silent> <buffer> q :close<CR>
    "Highlight the area that was yanked"
    " autocmd TextYankPost * silent!lua require('vim.highlight').on_yank({higroup = 'Visual', timeout = 200})
    autocmd BufWinEnter * :set formatoptions-=cro
    "Hides quick fix tabs from tabline"
    autocmd FileType qf set nobuflisted
  augroup end

  augroup _git
    autocmd!
    autocmd FileType gitcommit setlocal wrap
    autocmd FileType gitcommit setlocal spell
  augroup end

  augroup _markdown
    autocmd!
    autocmd FileType markdown setlocal wrap
    " autocmd FileType markdown setlocal spell
  augroup end

  augroup _auto_resize
    autocmd!
    autocmd VimResized * tabdo wincmd =
  augroup end

  augroup _alpha
    autocmd!
    "Hides tabline when alpha is open"
    autocmd User AlphaReady set showtabline=0 | autocmd BufUnload <buffer> set showtabline=2
  augroup end

]])

-- Get the group (we don't clear if it already exists)
local mygroup = vim.api.nvim_create_augroup("_general_settings", { clear = false })
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.highlight.on_yank({
			higroup = "Visual",
			group = mygroup,
			timeout = 200,
			desc = "Highlight the area that was yanked",
		})
	end,
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = { "*.hlsl", "*.hlsl*" },
	callback = function()
		vim.treesitter.start(nil, "hlsl")
	end,
})

-- Autoformat
-- augroup _lsp
--   autocmd!
--   autocmd BufWritePre * lua vim.lsp.buf.formatting()
-- augroup end

-- vim.api.nvim_create_autocmd("FileType", {
--     pattern = "json",
--     callback = function()
--         vim.tbl_deep_extend("force", vim.lsp.config, {})
--         vim.bo.filetype = "jsonc"
--     end,
-- })
vim.treesitter.language.register("jsonc", "json")
vim.filetype.add({
  extension = {
    json = "jsonc",
  },
})
vim.api.nvim_set_hl(0, "@error.jsonc", { fg = "NONE", bg = "NONE" })
vim.api.nvim_set_hl(0, "@error.json", { fg = "NONE", bg = "NONE" })
vim.api.nvim_set_hl(0, "jsonTrailingCommaError", { link = "Normal" })
