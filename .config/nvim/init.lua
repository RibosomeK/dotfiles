-- This file should located in ~/.config/nvim/init.lua

-- row number
vim.opt.number         = true
-- relative row numbr
vim.opt.relativenumber = true

-- indentation tab replace by 4 space
vim.opt.shiftwidth     = 4
vim.opt.smarttab       = true
-- never use tab
vim.opt.expandtab      = true
-- reduce tab masquerading
vim.opt.tabstop        = 8
vim.opt.softtabstop    = 0

-- remove search hightlight after hitting Enter
vim.keymap.set('n', '<CR>', ':noh<CR><CR>', { noremap = true })
-- auto centering with page-up and page-down
vim.keymap.set({'n', 'v'}, '<C-u>', '<C-u>zz', { noremap = true })
vim.keymap.set({'n', 'v'}, '<C-d>', '<C-d>zz', { noremap = true })

-- copy/paste from system clipboard
vim.keymap.set({'n', 'v'}, '<C-y>', '"+y')
vim.keymap.set({'n', 'v'}, '<C-p>', '"+p')

-- repeat macro
vim.keymap.set('n', '<F4>', '@a', { noremap = true })

-- remove ^M
vim.keymap.set('v', 'mm', ':s/\\r//g<CR>')

-- disable match parenthesis hightling
vim.g.loaded_matchparen = 1

-- Alt-w-w to switch windows
vim.keymap.set({'n', 't', 'i', 'v'}, '<A-w><A-w>', [[<C-\><C-n><C-w>w]])
-- Ctrl-Alt-\ to return normal mode in terminal mode
vim.keymap.set('t', '<C-A-\\>', [[<C-\><C-n>]])

-- tab to switch between buffers
vim.keymap.set({'n', 't', 'v'}, '<Tab>', ':bnext<CR>')

vim.api.nvim_create_user_command('Align',
    function(opts)
        local start_line = opts.line1
        local end_line   = opts.line2
        local delim      = opts.args
    
        if delim == '' then
            vim.notify('Align requires a delimiter string', vim.log.levels.ERROR)
            return
        end
    
        local lines     = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
        local new_lines = {}
        local max_width = 0
        local info      = {}   -- store (index, prefix, suffix, width)
    
        -- First pass: find delimiter positions and compute max prefix width
        for i, line in ipairs(lines) do
            local pos = string.find(line, delim, 1, true)  -- literal search
            if pos then
                local prefix = line:sub(1, pos - 1)
                local suffix = line:sub(pos + #delim)
                local width  = vim.fn.strdisplaywidth(prefix)  -- visual width (handles tabs, multibyte)
                max_width    = math.max(max_width, width)
                table.insert(info, { idx = i, prefix = prefix, suffix = suffix, width = width })
            else
                new_lines[i] = line   -- keep unchanged
            end
        end
    
        if #info == 0 then
            return   -- nothing to align
        end
    
        -- Second pass: add spaces to align delimiter at max_width
        for _, item in ipairs(info) do
            local spaces         = max_width - item.width
            local aligned_prefix = item.prefix .. string.rep(' ', spaces)
            new_lines[item.idx]  = aligned_prefix .. delim .. item.suffix
        end
    
        -- Fill in any lines that were not processed (should already be set)
        for i = 1, #lines do
            if new_lines[i] == nil then
                new_lines[i] = lines[i]
            end
        end
    
        vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, new_lines)
    end,
    { range = true, nargs = 1 }
)


-- Integrated terminal
vim.opt.hidden = true

local term_buf = nil
local term_height = 12
local term_maximized = false

-- Remember the editing window and buffer before fullscreen
local previous_win = nil
local previous_buf = nil

local function find_terminal()
    if term_buf and vim.api.nvim_buf_is_valid(term_buf)
        and vim.bo[term_buf].buftype == 'terminal' then
        vim.bo[term_buf].buflisted = false
        return term_buf
    end

    term_buf = nil

    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf)
            and vim.bo[buf].buftype == 'terminal' then
            vim.bo[buf].buflisted = false
            term_buf = buf
            return buf
        end
    end

    return nil
end

local function find_terminal_window()
    local buf = find_terminal()
    if not buf then return nil end

    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_buf(win) == buf then
            return win
        end
    end

    return nil
end

local function open_terminal()
    local buf = find_terminal()
    local win = find_terminal_window()

    -- Already visible: just focus it
    if win then
        vim.api.nvim_set_current_win(win)
        return
    end

    vim.cmd('botright ' .. term_height .. 'split')

    if buf then
        vim.api.nvim_win_set_buf(0, buf)
    else
        vim.cmd('terminal fish')
        term_buf = vim.api.nvim_get_current_buf()
        vim.bo[term_buf].buflisted = false
    end

    vim.cmd('startinsert')
end

local function restore_terminal()
    if not term_maximized then return end

    if previous_win and vim.api.nvim_win_is_valid(previous_win)
        and previous_buf and vim.api.nvim_buf_is_valid(previous_buf) then

        vim.api.nvim_set_current_win(previous_win)
        vim.api.nvim_win_set_buf(previous_win, previous_buf)
    end

    previous_win = nil
    previous_buf = nil
    term_maximized = false
end

local function toggle_terminal()
    if term_maximized then
        restore_terminal()
        return
    end

    local win = find_terminal_window()

    if win then
        vim.api.nvim_win_close(win, false)
    else
        open_terminal()
    end
end

-- :T [command]
vim.api.nvim_create_user_command('T', function(opts)
    open_terminal()

    if opts.args ~= '' then
        local buf = vim.api.nvim_get_current_buf()
        local chan = vim.bo[buf].channel

        if chan and chan > 0 then
            vim.fn.chansend(chan, opts.args .. '\n')
        end
    end

    vim.cmd('startinsert')
end, { nargs = '*' })

-- :THide
vim.api.nvim_create_user_command('THide', function()
    if term_maximized then
        restore_terminal()
        return
    end

    local win = find_terminal_window()

    if win then
        vim.api.nvim_win_close(win, false)
    end
end, {})

-- :TMax
vim.api.nvim_create_user_command('TMax', function()
    if term_maximized then
        restore_terminal()
        return
    end

    -- Find a normal editing window to use
    local host_win = vim.api.nvim_get_current_win()

    if vim.api.nvim_win_get_buf(host_win) == find_terminal() then
        host_win = nil

        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) ~= find_terminal() then
                host_win = win
                break
            end
        end
    end

    if not host_win then
        vim.notify('No editing window available', vim.log.levels.WARN)
        return
    end

    -- Remember the original editing buffer
    previous_win = host_win
    previous_buf = vim.api.nvim_win_get_buf(host_win)

    -- Ensure the terminal exists and is visible
    open_terminal()

    local term = find_terminal()
    local term_win = find_terminal_window()

    if not term or not term_win then
        previous_win = nil
        previous_buf = nil
        return
    end

    -- Replace the editing window with the terminal
    vim.api.nvim_win_set_buf(host_win, term)

    -- Remove the old terminal split if one existed
    if term_win ~= host_win and vim.api.nvim_win_is_valid(term_win) then
        vim.api.nvim_win_close(term_win, false)
    end

    vim.api.nvim_set_current_win(host_win)

    term_maximized = true
    vim.cmd('stopinsert')
end, {})

-- :TKill
vim.api.nvim_create_user_command('TKill', function()
    local buf = find_terminal()

    if not buf then
        vim.notify('No terminal found', vim.log.levels.WARN)
        return
    end

    -- Restore the editing buffer before deleting terminal
    if term_maximized then
        restore_terminal()
    end

    local win = find_terminal_window()

    if win then
        vim.api.nvim_win_close(win, true)
    end

    local chan = vim.bo[buf].channel

    if chan and chan > 0 then
        vim.fn.jobstop(chan)
    end

    if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_delete(buf, { force = true })
    end

    term_buf = nil
    term_maximized = false
    previous_win = nil
    previous_buf = nil

    vim.notify('Terminal killed')
end, {})

-- Terminal management
vim.keymap.set({'i', 'v', 't', 'n'}, '<A-\\>', toggle_terminal)  -- show or hide terminal
vim.keymap.set({'i', 'v', 't', 'n'}, '<A-w>m', '<cmd>TMax<CR>')  -- maximize
vim.keymap.set({'i', 'v', 't', 'n'}, '<A-w>k', '<cmd>TKill<CR>') -- kill

-- save and cargo check
vim.keymap.set({'i', 'v', 't', 'n'}, '<F9>', '<cmd>w<CR><cmd>T cargo check<CR>')
-- save and cargo run 
vim.keymap.set({'i', 'v', 't', 'n'}, '<F10>', '<cmd>w<CR><cmd>T cargo run<CR>')

-- Neovim configuration for the 'dired' plugin
vim.pack.add({
    { src = 'https://github.com/MunifTanjim/nui.nvim.git' }, -- dependency of dired
    { src = 'https://github.com/x3ero0/dired.nvim.git' },
})

require("dired").setup({
    show_banner = true,
})

vim.keymap.set({'i', 'v', 't', 'n'}, '<A-f>', '<cmd>Dired<CR>')

local function apply_scheme()
    vim.opt.termguicolors = true
    vim.cmd('syntax on')

    local red    = '#f92672'
    local blue   = '#66d9ef'
    local green  = '#a6e22e'
    local yellow = '#e4d973'
    local orange = '#ef8f1f'
    local purple = '#ae81ff'
    local black  = '#403e41'

    -- Universal Color Theme
    vim.api.nvim_set_hl(0, 'Normal',      { bg = black })
    vim.api.nvim_set_hl(0, 'NormalFloat', { bg = black })

    vim.api.nvim_set_hl(0, 'PreProc',     { fg = orange })

    vim.api.nvim_set_hl(0, 'Statement',   { fg = red })
    vim.api.nvim_set_hl(0, 'Operator',    { fg = red })
    vim.api.nvim_set_hl(0, 'Include',     { fg = red })
    vim.api.nvim_set_hl(0, 'Define',      { fg = red })

    vim.api.nvim_set_hl(0, 'Constant',    { fg = purple })
    vim.api.nvim_set_hl(0, 'Special',     { fg = purple })

    vim.api.nvim_set_hl(0, 'String',      { fg = yellow })
    vim.api.nvim_set_hl(0, 'Character',   { fg = yellow })

    vim.api.nvim_set_hl(0, 'Function',    { fg = blue })

    vim.api.nvim_set_hl(0, 'Type',        { fg = green })

    vim.api.nvim_set_hl(0, 'LineNr',      { fg = 'grey' })
    vim.api.nvim_set_hl(0, 'Comment',     { fg = 'grey' })

    vim.api.nvim_set_hl(0, 'Identifier',  { fg = 'white' })

    -- Rust
    vim.api.nvim_set_hl(0, 'rustSelf',    { fg = orange })
end

apply_scheme()

