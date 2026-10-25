-- Editor options and quality-of-life autocommands.
-- No plugins are installed here.

local config = require('config')

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- We do not use remote plugin providers. Disabling them keeps startup and
-- :checkhealth clean; language servers are external processes, not providers.
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0

-- Fail-safe state directories. `//` makes Neovim use full path names.
local state = vim.fn.stdpath('state')
local undo_dir = state .. '/undo//'
local swap_dir = state .. '/swap//'
vim.fn.mkdir(undo_dir, 'p')
vim.fn.mkdir(swap_dir, 'p')

local o = vim.opt

-- UI
o.termguicolors = true
o.background = 'dark'
o.number = true
o.relativenumber = false -- VS Code-like: absolute numbers
o.numberwidth = 4
o.signcolumn = 'yes:2'
o.cursorline = true
o.cursorlineopt = 'both'
o.laststatus = 3 -- one global statusline
o.showtabline = 0 -- buffers are picked with fzf; no tab bar
o.cmdheight = 1
o.showmode = false
o.ruler = false
o.showcmd = true
o.winborder = 'rounded'
o.pumheight = 12
o.pumwidth = 20
o.mouse = 'a'
o.mousescroll = 'ver:3,hor:6'
o.scrolloff = 8
o.sidescrolloff = 8
o.splitright = true
o.splitbelow = true
o.splitkeep = 'screen'
o.wrap = false
o.linebreak = true
o.breakindent = true
o.showbreak = '↪ '
o.fillchars = { eob = ' ' }
o.listchars = { tab = '» ', trail = '·', nbsp = '␣', extends = '›', precedes = '‹' }
o.list = false
o.foldenable = false
o.foldmethod = 'manual'
o.foldcolumn = '0'
o.colorcolumn = ''
o.conceallevel = 0
o.concealcursor = 'nc'

-- Editing
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4
o.autoindent = true
o.smartindent = true
o.backspace = 'indent,eol,start'
o.whichwrap:append('<>hl')
o.hidden = true
o.autoread = true
o.undofile = true
o.undodir = undo_dir
o.undolevels = 1000
o.swapfile = true
o.directory = swap_dir
o.backup = false
o.writebackup = true
o.sessionoptions = 'curdir,folds,help,tabpages,winsize,terminal'
o.viewoptions = 'cursor,folds,slash,unix'
o.formatoptions:remove('t') -- no automatic hard-wrapping while typing
o.textwidth = 0
o.virtualedit = ''

-- Search
o.ignorecase = true
o.smartcase = true
o.incsearch = true
o.hlsearch = true
o.inccommand = 'split'
o.grepprg = 'rg --vimgrep --smart-case --hidden --glob=!.git'
o.grepformat = '%f:%l:%c:%m'
o.wildignore:append({
  '*.o', '*.obj', '*.pyc', '*/__pycache__/*', '*/.git/*', '*/node_modules/*',
  '*/dist/*', '*/build/*', '*/.venv/*', '*/target/*',
})
o.wildmode = 'longest:full,full'

-- Keys / completion / speed
o.timeoutlen = 300
o.ttimeoutlen = 10
o.updatetime = 250
o.completeopt = 'menuone,noselect,popup'
o.path:append('**')
o.clipboard = 'unnamedplus'
o.shortmess:append('IcF')
o.report = 0

-- Filetype indentation. Anything not listed keeps its ftplugin defaults.
local indent = {
  lua = 2, javascript = 2, javascriptreact = 2, typescript = 2, typescriptreact = 2,
  html = 2, css = 2, scss = 2, less = 2, json = 2, jsonc = 2, yaml = 2,
  markdown = 2, sh = 2, bash = 2, toml = 2, vue = 2, svelte = 2,
  python = 4, c = 4, cpp = 4, go = 4, rust = 4,
}

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    local width = indent[ev.match]
    if width then
      vim.bo[ev.buf].shiftwidth = width
      vim.bo[ev.buf].tabstop = width
      vim.bo[ev.buf].softtabstop = width
    end
    if ev.match == 'gitcommit' then
      vim.bo[ev.buf].textwidth = 72
      vim.bo[ev.buf].spell = true
    end
  end,
})

-- Large-file guard: features check vim.b.large_file before starting LSP/treesitter.
vim.api.nvim_create_autocmd('BufReadPre', {
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if name == '' then
      return
    end
    local ok, stat = pcall(vim.uv.fs_stat, name)
    if ok and stat and stat.size and stat.size > config.large_file_bytes then
      vim.b[ev.buf].large_file = true
      vim.b[ev.buf].large_file_size = stat.size
    end
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  callback = function(ev)
    if vim.b[ev.buf].large_file then
      vim.wo.cursorline = false
    end
  end,
})

-- Restore the last cursor position when a file is reopened.
vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Flash yanked text briefly.
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    pcall(vim.hl.on_yank, { higroup = 'IncSearch', timeout = 150 })
  end,
})

-- Sensible terminal buffers.
-- NOTE: `number`, `relativenumber`, `signcolumn` and `foldcolumn` are window-local.
-- Passing them through `vim.bo[buf]` breaks fzf-lua's terminal (and any other
-- terminal opened by a plugin), so set them on the displaying windows only.
-- Do not call `startinsert` here: fzf-lua explicitly warns that a global
-- TermOpen startinsert interferes with its input. The IDE terminal toggle does
-- it for user terminals instead.
vim.api.nvim_create_autocmd('TermOpen', {
  callback = function(ev)
    vim.bo[ev.buf].scrollback = 10000
    for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
      vim.wo[win].number = false
      vim.wo[win].relativenumber = false
      vim.wo[win].signcolumn = 'no'
      vim.wo[win].foldcolumn = '0'
    end
  end,
})
