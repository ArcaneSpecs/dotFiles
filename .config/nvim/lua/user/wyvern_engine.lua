-- Wyvern Engine VFS path jump and completion

vim.cmd([[
  set includeexpr=VFSToPath(v:fname)
  function! VFSToPath(fname)
    let root = fnamemodify(getcwd(), ':p')
    let result = substitute(a:fname, '^//engine/', root . 'engine/assets/', '')
    let result = substitute(result, '^//game/', root . 'projects/RPG/content/', '')
    return result
  endfunction
]])

-- nvim-cmp VFS source
local cmp = require("cmp")

local vfs_source = {}
vfs_source.new = function()
	return setmetatable({}, { __index = vfs_source })
end

vfs_source.get_debug_name = function()
	return "vfs"
end

vfs_source.is_available = function()
	local ft = vim.bo.filetype
	return ft == "odin" or ft == "json" or ft == "yaml"
end

vfs_source.get_keyword_pattern = function()
	-- Match from '//' up to (but not including) the closing quote / EOL.
	-- Spaces are intentionally allowed so paths with spaces keep completing.
	return [=[//[^"'\n]*]=]
end

vfs_source.get_trigger_characters = function()
	return { "/" }
end

vfs_source.complete = function(_, params, callback)
	local before = params.context.cursor_before_line
	local roots = {
		{ prefix = "//engine/", dir = "engine/assets/" },
		{ prefix = "//game/", dir = "projects/RPG/content/" },
	}

	local items = {}
	for _, r in ipairs(roots) do
		local _, pos = before:find(r.prefix, 1, true)
		if pos then
			local partial = before:sub(pos + 1)
			local real_dir = vim.fn.getcwd() .. "/" .. r.dir
			local files = vim.fn.glob(real_dir .. partial .. "*", false, true)
			for _, f in ipairs(files) do
				local rel = f:sub(#real_dir + 1)
				local label = r.prefix .. rel
				if vim.fn.isdirectory(f) == 1 then
					label = label .. "/"
				end
				table.insert(items, {
					label = label,
					insertText = label,
					kind = vim.fn.isdirectory(f) == 1 and cmp.lsp.CompletionItemKind.Folder
						or cmp.lsp.CompletionItemKind.File,
					filterText = label,
				})
			end
		end
	end
	callback(items)
end

cmp.register_source("vfs", vfs_source.new())

-- Return the VFS path that contains the cursor, preserving spaces.
-- Strategy: find the quoted string (`"..."` or `'...'`) that contains the
-- cursor column and starts with `//`. Only if no such string is found do we
-- fall back to a whitespace-delimited WORD (for bare paths, which cannot
-- contain spaces anyway).
local function get_vfs_path_under_cursor()
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1 -- 1-indexed byte col

	for _, q in ipairs({ '"', "'" }) do
		local init = 0
		while true do
			local s, e = line:find(q .. "[^" .. q .. "]*" .. q, init + 1)
			if not s then break end
			if col >= s and col <= e then
				local content = line:sub(s + 1, e - 1)
				if content:sub(1, 2) == "//" then
					return content
				end
			end
			init = e
		end
	end

	return vim.fn.expand("<cWORD>")
end

local function vfs_gf()
	local path = get_vfs_path_under_cursor()
	if path == "" then return end

	vim.notify("vfs_gf path = " .. vim.inspect(path))

	local root = vim.fn.getcwd()
	path = path:gsub("^//engine/", root .. "/engine/assets/")
	path = path:gsub("^//game/",   root .. "/projects/RPG/content/")

	vim.cmd("edit " .. vim.fn.fnameescape(path))
end

vim.keymap.set("n", "gf", function()
	local path = get_vfs_path_under_cursor()

	-- Only intercept when it's a VFS path; otherwise behave like normal gf
	if not path or path:sub(1, 2) ~= "//" then
		vim.cmd("normal! gf")
		return
	end

	local root = vim.fn.getcwd()
	path = path:gsub("^//engine/", root .. "/engine/assets/")
	path = path:gsub("^//game/",   root .. "/projects/RPG/content/")

	vim.cmd("edit " .. vim.fn.fnameescape(path))
end, { desc = "gf (VFS-aware)" })
