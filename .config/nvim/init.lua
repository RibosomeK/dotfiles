-- This file should located in ~/.config/nvim/init.lua

-- row number
vim.opt.number = true
-- relative row numbr
vim.opt.relativenumber = true

-- indentation tab replace by 4 space
vim.opt.shiftwidth = 4
vim.opt.smarttab = true
-- never use tab
vim.opt.expandtab = true
-- reduce tab masquerading
vim.opt.tabstop = 8
vim.opt.softtabstop = 0

-- remove search hightlight after hitting Enter
vim.keymap.set('n', '<CR>', ':noh<CR><CR>', { noremap = true })
-- auto centering with page-up and page-down
vim.keymap.set({'n', 'v'}, '<C-u>', '<C-u>zz', { noremap = true })
vim.keymap.set({'n', 'v'}, '<C-d>', '<C-d>zz', { noremap = true })

vim.keymap.set('n', '<S-v>', '<C-v>', { noremap = true })

-- disable match parenthesis hightling
vim.g.loaded_matchparen = 1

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
    vim.api.nvim_set_hl(0, 'Normal', { bg = black })
    vim.api.nvim_set_hl(0, 'NormalFloat', { bg = black })

    vim.api.nvim_set_hl(0, 'PreProc', { fg = orange })

    vim.api.nvim_set_hl(0, 'Statement', { fg = red })
    vim.api.nvim_set_hl(0, 'Operator', { fg = red })
    vim.api.nvim_set_hl(0, 'Include', { fg = red })
    vim.api.nvim_set_hl(0, 'Define', { fg = red })

    vim.api.nvim_set_hl(0, 'Constant', { fg = purple })
    vim.api.nvim_set_hl(0, 'Special', { fg = purple })

    vim.api.nvim_set_hl(0, 'String', { fg = yellow })
    vim.api.nvim_set_hl(0, 'Character', { fg = yellow })

    vim.api.nvim_set_hl(0, 'Function', { fg = blue })

    vim.api.nvim_set_hl(0, 'Type', { fg = green })

    vim.api.nvim_set_hl(0, 'LineNr', { fg = 'grey' })
    vim.api.nvim_set_hl(0, 'Comment', { fg = 'grey' })

    vim.api.nvim_set_hl(0, 'Identifier', { fg = 'white' })

    -- Rust
    vim.api.nvim_set_hl(0, 'rustSelf', { fg = orange })
end

apply_scheme()
