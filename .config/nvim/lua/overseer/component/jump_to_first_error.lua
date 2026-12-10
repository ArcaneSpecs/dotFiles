-- return {
-- 	desc = "Open quickfix only on build failure, then parse and jump to error",
-- 	constructor = function(params)
-- 		return {
-- 			on_complete = function(self, task, status, result)
-- 				-- Check if quickfix has items AND the build failed
-- 				if status == "FAILURE" then
-- 					local qf_list = vim.fn.getqflist()
-- 					if #qf_list > 0 then
-- 						vim.cmd("copen") -- Open quickfix window at bottom
-- 						vim.cmd("normal! 3j") -- Move cursor down 2 lines to select an error
--
-- 						-- Parse current quickfix line for file path, line number, and column
-- 						local current_line = vim.fn.getline(".")
-- 						local fname, lnum_str, col_str = current_line:match("^|| (.-)%((%d+):(%d+)%) Error:")
-- 						local lnum = fname and tonumber(lnum_str)
-- 						local col = fname and tonumber(col_str)
--
-- 						if fname and lnum and col then
-- 							vim.cmd("wincmd k") -- Switch to window above (main editor)
-- 							vim.cmd("edit " .. vim.fn.fnameescape(fname)) -- Open the file
-- 							vim.api.nvim_win_set_cursor(0, { lnum, col - 1 }) -- Jump to parsed line and column
-- 						end
--
-- 						-- Quickfix remains open at bottom for reference
-- 					end
-- 				end
-- 			end,
-- 		}
-- 	end,
-- }

-- Toggle: false = clean one-line messages, true = include code/caret context
local SHOW_SNIPPETS = true

return {
	desc = "Open quickfix on build failure, parse output, jump to first error",
	constructor = function(params)
		return {
			on_complete = function(self, task, status, result)
				if status ~= "FAILURE" then
					return
				end

				local lines = vim.api.nvim_buf_get_lines(task:get_bufnr(), 0, -1, false)

				-- Overseer captures output through a PTY, which hard-wraps at
				-- its column width. Undo that wrap before parsing:
				--  * a wrapped continuation starts mid-word (e.g. ".odin…",
				--    "rt untyped…"), i.e. non-space, non-header chars
				--  * a fresh line starts with '/', whitespace, or is empty
				local function is_fresh_start(s)
					if s == "" then
						return true
					end
					if s:match("^%s") then
						return true
					end
					if s:match("^/%S*%(%d+:%d+%)") then
						return true
					end
					return false
				end

				-- PTY wrap column = length of the longest wrapped line
				local wrap_width = 0
				for i = 1, #lines - 1 do
					local l, nxt = lines[i], lines[i + 1]
					if #l > wrap_width and nxt ~= "" and not is_fresh_start(nxt) then
						wrap_width = #l
					end
				end

				-- Glue wrapped continuations back on. The PTY preserved any
				-- spaces that were between words, so joining with "" gives the
				-- correct text in both cases:
				--   "Cannot conve" + "rt …"  → "Cannot convert"
				--   "Cannot " + "convert …"  → "Cannot convert"
				local logical = {}
				local pending = nil
				for i, l in ipairs(lines) do
					pending = (pending or "") .. l
					local continues = i < #lines
						and wrap_width > 0
						and #l >= wrap_width
						and lines[i + 1] ~= ""
						and not is_fresh_start(lines[i + 1])
					if not continues then
						logical[#logical + 1] = pending
						pending = nil
					end
				end
				if pending then
					logical[#logical + 1] = pending
				end

				-- Parse logical lines into error entries
				local entries = {}
				local current = nil
				for _, line in ipairs(logical) do
					local fname, lnum, col, kind, rest = line:match("^(%S+)%((%d+):(%d+)%)%s+(.-):%s*(.*)$")

					if fname then
						if current then
							entries[#entries + 1] = current
						end
						local msg = rest ~= "" and (kind .. ": " .. rest) or (kind .. ":")
						msg = msg:gsub("%s+$", "")
						current = {
							filename = fname,
							lnum = tonumber(lnum),
							col = tonumber(col),
							message = msg,
							context = {},
						}
					elseif current then
						if line:match("^%s*$") then
							entries[#entries + 1] = current
							current = nil
						elseif line:match("^%s") then
							current.context[#current.context + 1] = line
						else
							entries[#entries + 1] = current
							current = nil
						end
					end
				end
				if current then
					entries[#entries + 1] = current
				end

				if #entries == 0 then
					vim.notify("Overseer: no errors parsed", vim.log.levels.WARN)
					vim.cmd("botright copen")
					return
				end

				local qf = {}
				for n, e in ipairs(entries) do
					if SHOW_SNIPPETS and n > 1 then
						qf[#qf + 1] = { text = "", valid = 0 }
					end
					qf[#qf + 1] = {
						filename = e.filename,
						lnum = e.lnum,
						col = e.col,
						text = e.message,
						valid = 1,
					}
					if SHOW_SNIPPETS then
						for _, ctx in ipairs(e.context) do
							qf[#qf + 1] = { text = ctx, valid = 0 }
						end
					end
				end

				vim.fn.setqflist({}, "r", { items = qf, title = "Build errors" })

				local editor_win = vim.api.nvim_get_current_win()
				vim.cmd("botright copen")
				vim.api.nvim_set_current_win(editor_win)

				local first = entries[1]
				vim.cmd("edit " .. vim.fn.fnameescape(first.filename))
				vim.api.nvim_win_set_cursor(0, { first.lnum, first.col - 1 })
			end,
		}
	end,
}
