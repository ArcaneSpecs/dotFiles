local options = {
    backup = false,                          -- creates a backup file per file edited
    clipboard = "unnamedplus",               -- allows neovim to access the system clipboard
    cmdheight = 2,                           -- more space in the neovim command line for displaying messages
    completeopt = { "menuone", "noselect" }, -- mostly just for cmp
    conceallevel = 0,                        -- so that `` is visible in markdown files
    fileencoding = "utf-8",                  -- the encoding written to a file
    hlsearch = true,                         -- highlight all matches on previous search pattern
    ignorecase = true,                       -- ignore case in search patterns
    mouse = "a",                             -- allow the mouse to be used in neovim
    pumheight = 10,                          -- pop up menu height
    showmode = false,                        -- we don't need to see things like -- INSERT -- anymore
    showtabline = 2,                         -- always show tabs
    smartcase = true,                        -- smart case
    smartindent = true,                      -- make indenting smarter again
    splitbelow = true,                       -- force all horizontal splits to go below current window
    splitright = true,                       -- force all vertical splits to go to the right of current window
    swapfile = false,                        -- creates a swapfile
    termguicolors = true,                    -- set term gui colors (most terminals support this)
    timeoutlen = 100,                        -- time to wait for a mapped sequence to complete (in milliseconds)
    undofile = true,                         -- enable persistent undo
    updatetime = 100,                        -- faster completion (4000ms default)
    writebackup = false,                     -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
    expandtab = false,                        -- convert tabs to spaces
    shiftwidth = 4,                          -- the number of spaces inserted for each indentation
    tabstop = 4,                             -- insert 4 spaces for a tab
    cursorline = true,                       -- highlight the current line
    number = true,                           -- set numbered lines
    relativenumber = true,                   -- set relative numbered lines
    numberwidth = 4,                         -- set number column width to 4 {default 4}
    signcolumn = "yes",                      -- always show the sign column, otherwise it would shift the text each time
    wrap = false,                            -- display lines as one long line
    scrolloff = 8,                           -- auto scroll
    sidescrolloff = 8,
    guifont = "monospace:h17",               -- the font used in graphical neovim applications
    foldlevel = 99,
    -- shellcmdflag="-ic"
}

-- Disable default file explorer
vim.g.loaded_netrw = 1

-- Begin Neovide settings
-- NOTE: Helper function for transparency formatting
local alpha = function()
    return string.format("%x", math.floor((255 * vim.g.transparency) or 0.8))
end
vim.g.neovide_transparency = 0.7
vim.g.transparency = 1.0
vim.g.neovide_background_color = "#121212" .. alpha()
-- End Neovide settings

vim.opt.shortmess:append "c"
vim.g.have_nerd_font = true

for k, v in pairs(options) do
    vim.opt[k] = v
end

vim.cmd "set whichwrap+=<,>,[,],h,l"
vim.cmd [[set iskeyword+=-]]
vim.cmd [[set formatoptions-=cro]] -- TODO: this doesn't seem to work
vim.cmd([[
augroup yaml_syntax
    autocmd!
    " autocmd BufNewFile,BufRead *.conf set filetype=yaml
    autocmd BufNewFile,BufRead *.conf set syntax=hyprlang
    autocmd BufNewFile,BufRead *.conf set filetype=hyprlang
    autocmd BufNewFile,BufRead *.wproject set syntax=hyprlang
    autocmd BufNewFile,BufRead *.wproject set filetype=hyprlang
    " autocmd BufNewFile,BufRead *.conf set syntax=yaml
    autocmd BufNewFile,BufRead *.make set filetype=make
    autocmd BufNewFile,BufRead *.make set syntax=make
    autocmd BufNewFile,BufRead *.xml set filetype=xml
    autocmd BufNewFile,BufRead *.xml set syntax=xml
    autocmd BufNewFile,BufRead *.wscene set filetype=json
    autocmd BufNewFile,BufRead *.wscene set syntax=json
    autocmd BufNewFile,BufRead *.wasset set filetype=json
    autocmd BufNewFile,BufRead *.wasset set syntax=json

    " autocmd BufNewFile,BufRead *.csv   set filetype=csv_semicolon
    " autocmd BufNewFile,BufRead *.dat   set filetype=csv_pipe
augroup END
]])
