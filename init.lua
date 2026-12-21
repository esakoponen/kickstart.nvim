-- Set <space> as the leader key
-- See `:help mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- [[ Setting options ]]
-- `:help option-list` lists them all; `:help 'name'` explains any single one.

-- Absolute number on the cursor line, relative on the rest, so 5j / 3k are countable at a glance.
vim.opt.number = true
vim.opt.relativenumber = true

-- Rounded borders on every floating window (hover, diagnostics, fzf-lua).
vim.opt.winborder = 'rounded'

-- Long lines run off the right edge instead of continuing on the next row, so one line stays one row.
vim.opt.wrap = false

-- Ignore the mouse entirely, so a stray touchpad brush cannot move the cursor or start a selection.
vim.opt.mouse = ''

-- mini.statusline already shows the mode; this drops the duplicate "-- INSERT --" on the last line.
vim.opt.showmode = false

-- When a line does wrap, the continuation keeps the indent of the line it belongs to.
vim.opt.breakindent = true

-- Persist undo history to disk, so `u` still reaches yesterday's edits after reopening a file.
vim.opt.undofile = true

-- Searches ignore case until you type a capital (or \C), which then makes the search exact.
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Always reserve the sign column, so git signs and diagnostics appearing never shift text sideways.
vim.opt.signcolumn = 'yes'

-- Idle milliseconds before CursorHold fires; this is what paces LSP document highlight.
vim.opt.updatetime = 250

-- How long Neovim waits for the rest of a multi-key mapping, and so when which-key will pop up.
vim.opt.timeoutlen = 300

-- New splits open right and below, rather than pushing the current buffer out of position.
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Keep the text you are reading visually still when a split opens or closes above it.
vim.opt.splitkeep = 'screen'

-- How tabs, trailing spaces and non-breaking spaces are drawn *when* 'list' is on. Off by
-- default, since the texture is a distraction outside review; <leader>ul turns it on.
vim.opt.list = false
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Hide the ~ filler that would otherwise mark every row past the end of the buffer.
vim.opt.fillchars = { eob = ' ' }

-- Fold by syntax tree rather than by indent, so a fold is a real function or block. Files open
-- fully unfolded (foldlevel 99) so nothing is hidden until asked for. Neovim's own fold keys do
-- the work and need no remapping: za toggles the fold at the cursor, zR opens all, zM closes all.
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldlevel = 99
vim.opt.foldtext = ''    -- show the folded line itself, highlighted, instead of a summary string
vim.opt.foldcolumn = '0' -- no extra gutter; a closed fold is already visible in the text

-- Live preview of :s/// as you type it, with off-screen matches shown in a temporary split.
vim.opt.inccommand = 'split'

-- Subtle highlight on the line the cursor sits on.
vim.opt.cursorline = true

-- Start scrolling this many lines/columns before the cursor reaches the edge, instead of at it.
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 8

-- Scroll wrapped lines by screen row rather than jumping a whole logical line (only bites when wrap is on).
vim.opt.smoothscroll = true

-- In Visual-block mode only, allow the cursor past end-of-line, so ragged lines still select as a rectangle.
vim.opt.virtualedit = 'block'

-- Cap the completion popup at 10 rows, so a long candidate list cannot swallow the window.
vim.opt.pumheight = 10

-- One statusline for the whole window instead of one per split: less chrome once splits are open.
vim.opt.laststatus = 3

-- Winbar: "[3] ~/src/app/main.py[+]" at the top of every window. The count is the listed buffers,
-- as :ls and <leader><leader> list them; a long path is cut from the left, so the name stays.
-- Floats (pickers, hover, zen mode) never use the global value, so they get no bar.
vim.o.winbar = '[%{len(filter(range(1, bufnr("$")), "buflisted(v:val)"))}] %<%F%m%r'

-- Share the system clipboard with the unnamed register, so y and p work across applications
-- (under WSL that is the Windows clipboard, through wl-clipboard).
-- Trade-off: d and x overwrite it too. Use "0p to paste the last *yank* specifically.
vim.opt.clipboard = 'unnamedplus'

-- Make <C-o>/<C-i> behave as a real stack, and restore the scroll position when jumping back.
vim.opt.jumpoptions = 'stack,view,clean'

-- Prompt to save rather than failing with E37 when :q would discard unsaved changes.
vim.opt.confirm = true

-- [[ Shell: PowerShell 7 ]]
-- Used by :terminal, :! and system(). Guarded on pwsh being present so the config still loads
-- on a machine without it, where Neovim keeps its own default ($SHELL on Linux, cmd.exe on Windows).
-- These settings follow `:help shell-pwsh` rather than being hand-rolled; the parts matter:
--   -NoProfile          start-up is not slowed by a user profile, and behaviour is reproducible
--   InputEncoding/...   forces UTF-8 both ways, otherwise non-ASCII output arrives mangled
--   Out-File:Encoding   makes redirection write UTF-8 too, not the legacy codepage
--   OutputRendering     strips the ANSI colour codes pwsh 7 emits, which would show as escapes
--   shellquote/xquote   cleared, because PowerShell does its own quoting
--   shelltemp = false   pipe command output instead of going via a temporary file
if vim.fn.executable('pwsh') == 1 then
  vim.opt.shell = 'pwsh'
  vim.opt.shellcmdflag = table.concat({
    '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command',
    '[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();',
    "$PSDefaultParameterValues['Out-File:Encoding']='utf8';",
    "$PSStyle.OutputRendering='PlainText';",
  }, ' ')
  vim.opt.shellredir = '> %s 2>&1'
  vim.opt.shellpipe = '> %s 2>&1'
  vim.opt.shellquote = ''
  vim.opt.shellxquote = ''
  vim.opt.shelltemp = false
  vim.env.__SuppressAnsiEscapeSequences = 1 -- workaround pwsh still needs; harmless once it does not
end

-- Indentation: 4 spaces everywhere. guess-indent overrides these per file when a file disagrees.
vim.opt.expandtab = true -- <Tab> inserts spaces, never a literal tab character
vim.opt.tabstop = 4      -- display width of a tab character that is already in the file
vim.opt.softtabstop = 4  -- how far <Tab> and <BS> move in insert mode
vim.opt.shiftwidth = 4   -- how far >>, << and autoindent shift

-- Sort diagnostics worst-first, and name the source only when more than one is reporting.
-- Borders come from 'winborder' above, so no border option is needed here.
vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2, source = 'if_many' },
  float = { source = 'if_many' },
})

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- [[ Config maintenance ]]
-- <leader>r is reserved for editing and maintaining this configuration: r as in vim*rc*.
-- Every key here either opens part of the config or runs one of the commands that keeps it
-- working, so the whole group can be browsed by pressing <leader>r and reading the menu.
-- rr sources whatever Lua/Vim buffer is current, which in practice means this file.
vim.keymap.set('n', '<leader>rc', '<cmd>edit $MYVIMRC<CR>', { desc = 'Edit init.lua' })
vim.keymap.set('n', '<leader>rv', '<cmd>vsplit $MYVIMRC<CR>', { desc = 'Edit init.lua in a [V]ertical split' })
vim.keymap.set('n', '<leader>rr', '<cmd>update<CR><cmd>source<CR>', { desc = '[R]eload current Lua/Vim buffer' })
vim.keymap.set('n', '<leader>rd', function() vim.cmd.Oil(vim.fn.stdpath('config')) end, { desc = 'Config [D]irectory in oil' })
vim.keymap.set('n', '<leader>rp', '<cmd>packupdate<CR>', { desc = 'Update [P]lugins (:packupdate)' })
vim.keymap.set('n', '<leader>rm', '<cmd>Mason<CR>', { desc = '[M]ason: servers, formatters, linters' })
vim.keymap.set('n', '<leader>rh', '<cmd>checkhealth<CR>', { desc = 'Check[h]ealth' })

vim.keymap.set('n', '<leader>w', '<cmd>write<CR>', { desc = '[W]rite buffer' })

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Nordic layout: [ and ] need AltGr, so use the free home-row keys instead.
-- `remap = true` is required so plugin-defined pairs (]d, ]c, ]q, ...) resolve through them.
vim.keymap.set({ 'n', 'x', 'o' }, 'ö', '[', { remap = true, desc = 'Prev ([) prefix' })
vim.keymap.set({ 'n', 'x', 'o' }, 'ä', ']', { remap = true, desc = 'Next (]) prefix' })

-- Show the diagnostics for the current line in a floating window.
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Open diagnostic float' })

-- Collect the buffer's diagnostics into the location list (window-local, not the quickfix list).
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostics to location list' })

-- <leader>x holds lists. xq shows the quickfix list (grr, :make, fzf-lua's alt-q) or hides it if open.
vim.keymap.set('n', '<leader>xq', function()
  vim.cmd(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and 'cclose' or 'copen')
end, { desc = '[Q]uickfix list (toggle)' })

-- Neovim's cfilter (an opt-in package): :Cfilter /pat/ keeps the quickfix entries whose file or text
-- matches, :Cfilter! drops them, :Lfilter does the same to the location list. :colder undoes it.
vim.cmd.packadd('cfilter')

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- A shell in a full-width split along the bottom on <leader>t, so the code stays visible above it.
-- The buffer is kept between toggles, so hiding the window leaves the shell running with its
-- scrollback intact rather than starting a new one each time.
-- To dismiss it: <Esc><Esc> to leave terminal mode, then <leader>t.
local terminal = { buf = nil, win = nil }
local function toggle_terminal()
  if terminal.win and vim.api.nvim_win_is_valid(terminal.win) then
    vim.api.nvim_win_hide(terminal.win)
    terminal.win = nil
    return
  end
  local reused = terminal.buf and vim.api.nvim_buf_is_valid(terminal.buf)
  terminal.win = vim.api.nvim_open_win(reused and terminal.buf or vim.api.nvim_create_buf(false, true), true, {
    split = 'below',
    win = -1, -- -1: a split of the whole editor, not of the current window
    height = math.floor(vim.o.lines * 0.3),
  })
  local wo = vim.wo[terminal.win]
  wo.winfixheight = true -- <C-w>= and new splits leave its height alone
  wo.number, wo.relativenumber, wo.signcolumn = false, false, 'no' -- no gutter inside the shell
  if not reused then
    vim.cmd.terminal() -- runs 'shell': bash on Linux and WSL, PowerShell 7 on Windows (set above)
    terminal.buf = vim.api.nvim_get_current_buf()
  end
  vim.cmd.startinsert()
end
vim.keymap.set('n', '<leader>t', toggle_terminal, { desc = '[T]erminal' })

-- Disable arrow keys in normal mode
vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Move between splits with one keystroke instead of <C-w> then a direction.
-- <C-l> was :nohlsearch + :diffupdate + redraw; <Esc> above already clears the search highlight.
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Go to left window' })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Go to lower window' })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Go to upper window' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Go to right window' })

-- Join lines without the cursor jumping to the seam: mark, join, return to the mark.
vim.keymap.set('n', 'J', 'mzJ`z', { desc = 'Join line, keep cursor put' })

-- Stay in Visual after shifting, so >>>> is just > pressed four times.
vim.keymap.set('x', '<', '<gv', { desc = 'Shift left, keep selection' })
vim.keymap.set('x', '>', '>gv', { desc = 'Shift right, keep selection' })

-- Recentre after a half-page jump or a search hit, so the cursor never lands at a screen edge.
-- zv additionally opens a fold the match is hidden inside.
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Half page down, centred' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Half page up, centred' })
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search hit, centred' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Prev search hit, centred' })

-- Replace a selection without losing what you copied: plain p would swap the register contents.
vim.keymap.set('x', '<leader>p', '"_dP', { desc = '[P]aste over, keep register' })

-- Delete into the black hole register, for throwing text away without disturbing the clipboard.
vim.keymap.set({ 'n', 'x' }, '<leader>d', '"_d', { desc = '[D]elete to black hole' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Briefly highlight the region that was just yanked or pasted; try it with `yap`.
--  See `:help vim.hl.hl_op()` (replaced vim.highlight.on_yank / vim.hl.on_yank)
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight yanked/pasted text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- [[ Ruler: a faint vertical line just past the ideal maximum line width ]]
-- 80 columns is the Unix convention (80x24 terminals such as the VT100, which inherited the
-- 80-column punch card) and still the Linux kernel's preferred limit for code. So the line sits in
-- column 81: text should end left of it. A filetype that sets its own 'textwidth' gets the line
-- one past that instead, via '+1': 73 for commit messages (72), 101 for Rust (rustfmt's 100).
-- Special buffers (help, oil, quickfix, terminals, debug panels) get no line.
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType', 'TermOpen' }, {
  group = vim.api.nvim_create_augroup('ruler', { clear = true }),
  callback = function()
    vim.opt_local.colorcolumn = vim.bo.buftype ~= '' and '' or vim.bo.textwidth > 0 and '+1' or '81'
  end,
})

-- Draw the line faintly: the background nudged 6% towards the text colour, recomputed on every
-- colorscheme change so it stays a hint in light and dark schemes alike.
local function set_ruler_hl()
  local n = vim.api.nvim_get_hl(0, { name = 'Normal', link = false })
  if not (n.bg and n.fg) then return end
  local rgb = 0
  for _, shift in ipairs({ 16, 8, 0 }) do
    local bg, fg = bit.band(bit.rshift(n.bg, shift), 255), bit.band(bit.rshift(n.fg, shift), 255)
    rgb = rgb + bit.lshift(math.floor(bg + (fg - bg) * 0.06 + 0.5), shift)
  end
  vim.api.nvim_set_hl(0, 'ColorColumn', { bg = rgb })
end
set_ruler_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('ruler-colour', { clear = true }),
  callback = set_ruler_hl,
})

-- [[ Markdown: gw and gq wrap at 80 columns, just left of the ruler ]]
-- Without a 'textwidth' they wrap at the window width, capped at 79. Wrapping stays on request:
-- the ftplugin's wrap-while-typing ('t', and 'c' for list items and quotes) is switched off.
vim.api.nvim_create_autocmd('FileType', { pattern = 'markdown', callback = function()
  vim.bo.textwidth = 80
  vim.opt_local.formatoptions:remove({ 't', 'c' })
end })

-- [[ Markdown: gf follows the [text](target) link under the cursor ]]
-- Neovim's gf works only with the cursor on the path itself and fails on FILE.md#heading, and gx
-- hands a local .md file to the system's default app. This gf takes the link from anywhere in it,
-- opens the file here (relative to this file), jumps to its #heading, and sends web links to the
-- browser as gx does. Off a link it is the ordinary gf. <C-o> comes back.
local function slug(heading) -- GitHub's anchor rule: lowercase, drop punctuation, spaces to '-'
  local kept = vim.tbl_filter(function(ch) -- charclass 2 is a word character, ä and ö included
    return ch == ' ' or ch == '-' or vim.fn.charclass(ch) == 2
  end, vim.fn.split(vim.fn.tolower(heading), '\\zs'))
  return (table.concat(kept):gsub(' ', '-'))
end
local function follow_markdown_link()
  local line, col = vim.api.nvim_get_current_line(), vim.api.nvim_win_get_cursor(0)[2] + 1
  local target
  for s, t, e in line:gmatch('()%[[^%]]*%]%(<?([^)%s>]+)>?[^)]*%)()') do
    if col >= s and col < e then target = t break end
  end
  if not target then return vim.cmd('normal! gf') end
  if target:match('^%a[%w+.-]*:') then return vim.ui.open(target) end -- https:, mailto: ...
  local path, anchor = target:match('^([^#]*)#?(.*)$')
  vim.cmd("normal! m'") -- so <C-o> returns here even when the link points into this file
  if path ~= '' then
    path = vim.uri_decode(path)
    if not vim.startswith(path, '/') and not path:match('^%a:') then
      path = vim.fs.joinpath(vim.fs.dirname(vim.api.nvim_buf_get_name(0)), path)
    end
    vim.cmd.edit(vim.fn.fnameescape(vim.fs.normalize(path)))
  end
  if anchor ~= '' then
    for i, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
      local heading = l:match('^#+%s+(.-)%s*$')
      if heading and slug(heading) == anchor:lower() then return vim.api.nvim_win_set_cursor(0, { i, 0 }) end
    end
  end
end
vim.api.nvim_create_autocmd('FileType', { pattern = 'markdown', callback = function(ev)
  vim.keymap.set('n', 'gf', follow_markdown_link, { buffer = ev.buf, desc = 'Follow the link under the cursor' })
end })

-- Run build steps for plugins that need them after install/update.
-- See `:help vim.pack-events`
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name = ev.data.spec.name
    if ev.data.kind ~= 'install' and ev.data.kind ~= 'update' then return end
    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

-- Add all plugins at once
vim.pack.add({
  -- Colorschemes (both installed; pick between them at runtime with <leader>uc)
  'https://github.com/folke/tokyonight.nvim',
  -- `name` is needed here: the repo is called "nvim", which would be a confusing directory
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
  -- Popup listing the keys that can follow the prefix you just typed
  'https://github.com/folke/which-key.nvim',
  -- Remembers which files were open, per directory and git branch
  'https://github.com/folke/persistence.nvim',
  -- One centred column, everything else hidden, on demand
  'https://github.com/folke/zen-mode.nvim',
  -- Browser preview for markdown and HTML, with mermaid diagrams and KaTeX maths rendered
  'https://github.com/brianhuster/live-preview.nvim',
  -- Fuzzy finder (files, live grep, buffers, help)
  'https://github.com/ibhagwan/fzf-lua',
  -- File explorer as an editable buffer
  'https://github.com/stevearc/oil.nvim',
  -- Auto-detect indent style/width per file
  'https://github.com/NMAC427/guess-indent.nvim',
  -- Git gutter signs + hunk navigation
  'https://github.com/lewis6991/gitsigns.nvim',
  -- Small independent modules: better text objects + surround editing + statusline
  'https://github.com/nvim-mini/mini.nvim',
  -- Accurate, fast syntax highlighting + indentation
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  -- Select/move/swap by syntax node, and the textobject queries mini.ai reads
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
  -- Close </div> as soon as <div> is typed, in HTML/JSX/HEEx
  'https://github.com/windwp/nvim-ts-autotag',
  -- Completion engine (text prediction as you type); snippets go through Neovim's own vim.snippet
  -- A library of ready-made snippets; pure data, blink discovers it on the runtimepath by itself
  'https://github.com/rafamadriz/friendly-snippets',
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
  -- LSP client config + automatic language-server installer
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
  -- Formatting on demand / on save
  'https://github.com/stevearc/conform.nvim',
  -- Standalone linters (for style/lint rules the LSP doesn't cover)
  'https://github.com/mfussenegger/nvim-lint',
  -- A spinning ASCII donut, purely for fun
  'https://github.com/NStefan002/donut.nvim',
  -- Debugger (DAP client), and the bridge that configures the debug adapters mason installs
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/jay-babu/mason-nvim-dap.nvim',
  -- Debugger UI: variables, watches, call stack, breakpoints and the REPL in one panel
  { src = 'https://github.com/igorlfs/nvim-dap-view', version = vim.version.range('1.*') },
  -- Test runner: nearest test, file or whole suite, through each language's own test command
  'https://github.com/vim-test/vim-test',
})

-- [[ Colorscheme ]]
-- Both variants must be configured before one is applied, since setup() decides
-- what the `tokyonight`/`catppuccin` names resolve to.
require('tokyonight').setup({ style = 'night' })   -- storm | moon | night | day
require('catppuccin').setup({ flavour = 'mocha' }) -- latte | frappe | macchiato | mocha

-- The chosen scheme is remembered in Neovim's state directory, outside this repo.
local colorscheme_file = vim.fs.joinpath(vim.fn.stdpath('state'), 'colorscheme')

-- Record every colorscheme change, wherever it came from (:colorscheme, the picker below).
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('remember-colorscheme', { clear = true }),
  callback = function(ev)
    vim.fn.writefile({ ev.match }, colorscheme_file)
  end,
})

-- Restore last session's choice; fall back if the file is missing or names a scheme that is gone.
local saved = vim.fn.filereadable(colorscheme_file) == 1 and vim.fn.readfile(colorscheme_file)[1] or nil
if not (saved and pcall(vim.cmd.colorscheme, saved)) then
  vim.cmd.colorscheme('tokyonight-night')
end

-- [[ which-key: shows what can follow a half-typed key sequence ]]
-- It reads the `desc` field of every keymap, so a mapping without one shows as raw Lua.
require('which-key').setup({
  preset = 'helix',                 -- centred column; 'classic' and 'modern' are the alternatives
  delay = vim.o.timeoutlen,         -- pop up in step with the mapping timeout rather than before it
  icons = { mappings = false },     -- text only, matching the icon-free statusline
})

-- Name the prefixes, so the popup reads as a menu instead of a flat key dump.
-- `proxy` is what makes the Nordic bracket keys work: ö is a mapping *to* [, so
-- without it which-key would show an empty group rather than everything under [.
require('which-key').add({
  { '<leader>b', group = 'Buffer' },
  { '<leader>c', group = 'Code' },
  { '<leader>g', group = 'Git' },
  { '<leader>s', group = 'Search' },
  -- Capital S, because <leader>q is already the diagnostics loclist here.
  { '<leader>S', group = 'Session' },
  { '<leader>u', group = 'UI / toggle' },
  { '<leader>r', group = 'Config' },
  { '<leader>x', group = 'Lists' },
  { '<leader>D', group = 'Debug' },
  { '<leader>T', group = 'Test' },
  { 'ö', proxy = '[', group = 'Prev ([)' },
  { 'ä', proxy = ']', group = 'Next (])' },
})

-- [[ Sessions ]]
-- HEADS UP, this is the one thing here that acts on its own: setup() registers a VimLeavePre
-- autocmd, so quitting records which files were open. It writes only to
-- stdpath('state')/sessions, keyed by directory and git branch, and never touches the project.
-- `need = 1` means quitting an empty Neovim writes nothing. Restoring is always manual, below.
-- <leader>Sd cancels saving for the current session when you would rather not record it.
require('persistence').setup()
-- git mergetool/difftool start Neovim in diff mode on temp files; saving that would replace the real session.
vim.api.nvim_create_autocmd('VimEnter', { callback = function() if vim.o.diff then require('persistence').stop() end end })

vim.keymap.set('n', '<leader>Ss', function() require('persistence').load() end, { desc = '[S]ession restore (this dir)' })
vim.keymap.set('n', '<leader>Sl', function() require('persistence').load({ last = true }) end, { desc = '[S]ession restore [L]ast' })
vim.keymap.set('n', '<leader>Sf', function() require('persistence').select() end, { desc = '[S]ession pick from list' })
vim.keymap.set('n', '<leader>Sd', function() require('persistence').stop() end, { desc = '[S]ession do not save on exit' })

-- [[ Zen mode ]]
-- Purely on demand. Hides the number and sign columns as well as narrowing the window, so
-- nothing but the text remains; press it again to restore the previous layout exactly.
require('zen-mode').setup({
  window = {
    width = 100,
    options = { number = false, relativenumber = false, signcolumn = 'no' },
  },
})
vim.keymap.set('n', '<leader>uz', '<cmd>ZenMode<CR>', { desc = 'Toggle [Z]en mode' })

-- [[ Markdown preview ]]
-- Serves the current file to the browser and reloads it as you type. The server is written in Lua,
-- so unlike the usual markdown-preview plugins there is no Node or Deno to install and nothing to
-- rebuild after :packupdate. It binds 127.0.0.1 only, and runs solely while a preview is open.
-- WSL runs no Linux browser of its own: wslview (from the wslu package) hands the URL to
-- Windows. On a plain Linux desktop and on Windows, 'default' already does the right thing.
require('livepreview.config').set({
  picker = 'fzf-lua', -- :LivePreview pick reuses the finder already configured here
  sync_scroll = true, -- the browser follows the cursor
  browser = vim.fn.has('wsl') == 1 and 'wslview' or 'default',
})
vim.keymap.set('n', '<leader>up', '<cmd>LivePreview start<CR>', { desc = '[P]review in browser' })
vim.keymap.set('n', '<leader>uP', '<cmd>LivePreview close<CR>', { desc = '[P]review stop' })

-- List the mappings that only exist in this buffer (LSP, oil, gitsigns).
vim.keymap.set('n', '<leader>?', function()
  require('which-key').show({ global = false })
end, { desc = 'Buffer-local keymaps' })

require('fzf-lua').setup({})
-- fzf-lua shells out to fzf, ripgrep (rg) and fd: apt or pacman on Linux (LINUX-SETUP.md),
-- winget on Windows.

local fzf = require('fzf-lua')
vim.keymap.set('n', '<leader>sh', fzf.help_tags, { desc = '[S]earch [H]elp' })
vim.keymap.set('n', '<leader>sk', fzf.keymaps, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>sf', fzf.files, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>sp', fzf.builtin, { desc = '[S]earch [P]ickers (list every fzf-lua picker)' })

-- Symbols: function, class, module and method names, rather than file names or raw text.
-- ss covers the current file and sS the whole project. Both come from the language server, so
-- they know what a symbol *is*; st asks treesitter instead, which needs no server running and is
-- therefore the only one of the three that works in Erlang here.
-- The built-in gO does the same job as ss, but dumps into the location list instead of a picker.
vim.keymap.set('n', '<leader>ss', fzf.lsp_document_symbols, { desc = '[S]earch [S]ymbols (this file)' })
vim.keymap.set('n', '<leader>sS', fzf.lsp_live_workspace_symbols, { desc = '[S]earch [S]ymbols (project)' })
vim.keymap.set('n', '<leader>st', fzf.treesitter, { desc = '[S]earch [T]reesitter symbols (no LSP needed)' })
vim.keymap.set('n', '<leader>sw', fzf.grep_cword, { desc = '[S]earch current [W]ord' })

-- Code navigation through the language server, as pickers with a preview pane rather than a flat
-- list. grr already lists references in the quickfix window; <leader>cr shows the same data with a
-- preview and type-to-filter, which is what makes forty call sites manageable.
-- The call hierarchy pair is the one thing grr cannot do: references answer "who calls this" one
-- level deep, while incoming calls can be walked up the chain repeatedly.
vim.keymap.set('n', '<leader>cr', fzf.lsp_references, { desc = '[C]ode [R]eferences (preview)' })
vim.keymap.set('n', '<leader>ci', fzf.lsp_incoming_calls, { desc = '[C]ode [I]ncoming calls (who calls this)' })
vim.keymap.set('n', '<leader>co', fzf.lsp_outgoing_calls, { desc = '[C]ode [O]utgoing calls (what this calls)' })
vim.keymap.set('n', '<leader>sg', fzf.live_grep, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader>sd', fzf.diagnostics_workspace, { desc = '[S]earch [D]iagnostics' })
vim.keymap.set('n', '<leader>sr', fzf.resume, { desc = '[S]earch [R]esume' })
vim.keymap.set('n', '<leader>s.', fzf.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
vim.keymap.set('n', '<leader><leader>', fzf.buffers, { desc = '[ ] Find existing buffers' })

-- Browse colorschemes with live preview; the choice is persisted by the autocmd above.
vim.keymap.set('n', '<leader>uc', fzf.colorschemes, { desc = 'Change [C]olorscheme' })

-- Git pickers. These are repo-wide, unlike the gitsigns mappings which act on the current hunk.
-- <leader>gg is the hub: it lists changed files and can stage/unstage them from the picker.
vim.keymap.set('n', '<leader>gg', fzf.git_status, { desc = '[G]it status' })
vim.keymap.set('n', '<leader>gl', fzf.git_commits, { desc = '[G]it [L]og (repo)' })
vim.keymap.set('n', '<leader>gL', fzf.git_bcommits, { desc = '[G]it [L]og (this file)' })
vim.keymap.set('n', '<leader>gB', fzf.git_branches, { desc = '[G]it [B]ranches' })

vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })
require('oil').setup({
  view_options = { show_hidden = true },
})

-- Windows has no single root above C:/, so oil's parent action at a drive root tries to list the
-- machine's drives -- and it does that by shelling out to `wmic`, which Windows 11 no longer
-- ships. The result is E475 "'wmic' is not executable" and a buffer stuck on "loading".
-- Intercept `-` at a drive root and offer the drives found here instead. vim.uv.fs_stat needs no
-- subprocess, takes a few milliseconds for A-Z, and naturally skips drives that exist but hold no
-- media, such as an empty card reader.
if vim.fn.has('win32') == 1 then
  local function drive_roots()
    local roots = {}
    for letter in ('ABCDEFGHIJKLMNOPQRSTUVWXYZ'):gmatch('.') do
      local root = letter .. ':/'
      if vim.uv.fs_stat(root) then roots[#roots + 1] = root end
    end
    return roots
  end

  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'oil',
    group = vim.api.nvim_create_augroup('oil-windows-drive-root', { clear = true }),
    callback = function(ev)
      vim.keymap.set('n', '-', function()
        -- get_current_dir() returns a trailing-separator path, so a drive root looks like `C:\`
        local dir = require('oil').get_current_dir()
        if not (dir and dir:match('^%a:[/\\]$')) then
          require('oil').open() -- not at a root, so oil's own parent behaviour is correct
          return
        end
        local roots = drive_roots()
        if #roots < 2 then
          vim.notify(dir .. ' is the only drive ready; nothing above it', vim.log.levels.INFO)
          return
        end
        require('fzf-lua').fzf_exec(roots, {
          prompt = 'Drive> ',
          actions = { default = function(selected) require('oil').open(selected[1]) end },
        })
      end, { buffer = ev.buf, desc = 'Parent directory, or pick a drive at a drive root' })
    end,
  })
end

require('guess-indent').setup({})

require('gitsigns').setup({
  signs = {
    add = { text = '+' },
    change = { text = '~' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  },
  -- Buffer-local, so these only exist in a file git actually tracks.
  on_attach = function(bufnr)
    local gs = require('gitsigns')
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = 'Git: ' .. desc })
    end

    -- äh/öh step between changes; capital H jumps straight to the last/first one in the file.
    -- 'h' rather than the more usual 'c' because ]c/[c is diff mode's own change motion.
    map('n', ']h', function() gs.nav_hunk('next') end, 'Next hunk')
    map('n', '[h', function() gs.nav_hunk('prev') end, 'Prev hunk')
    map('n', ']H', function() gs.nav_hunk('last') end, 'Last hunk')
    map('n', '[H', function() gs.nav_hunk('first') end, 'First hunk')

    -- Stage or discard just the change under the cursor, or exactly the lines selected.
    -- stage_hunk toggles: run it on an already-staged hunk to unstage it again.
    map('n', '<leader>gs', gs.stage_hunk, 'Stage hunk')
    map('n', '<leader>gr', gs.reset_hunk, 'Reset hunk')
    map('x', '<leader>gs', function() gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'Stage selection')
    map('x', '<leader>gr', function() gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'Reset selection')
    map('n', '<leader>gS', gs.stage_buffer, 'Stage whole buffer')
    map('n', '<leader>gR', gs.reset_buffer, 'Reset whole buffer')
    map('n', '<leader>gU', gs.reset_buffer_index, 'Unstage whole buffer')

    -- Inspect without leaving the file: the diff inline or in a popup, who wrote the line or every
    -- line, or a full diff split against the index (gd) or the last commit (gD).
    map('n', '<leader>gp', gs.preview_hunk_inline, 'Preview hunk inline')
    map('n', '<leader>gP', gs.preview_hunk, 'Preview hunk in a popup')
    map('n', '<leader>gb', function() gs.blame_line({ full = true }) end, 'Blame line')
    map('n', '<leader>ga', gs.blame, 'Annotate: blame every line in a split')
    map('n', '<leader>gd', gs.diffthis, 'Diff this file against the index')
    map('n', '<leader>gD', function() gs.diffthis('~') end, 'Diff this file against the last commit')

    -- Changes as a list: this buffer's hunks, or every hunk in the repository, in the quickfix list.
    map('n', '<leader>gq', gs.setqflist, 'Hunks of this file to quickfix')
    map('n', '<leader>gQ', function() gs.setqflist('all') end, 'Hunks of the repo to quickfix')

    -- Revisions: a commit hash under the cursor is used as is; otherwise prompt, pre-filled.
    local function with_rev(default, run)
      local word = vim.fn.expand('<cword>')
      if #word >= 7 and #word <= 40 and word:match('^%x+$') and word:match('%a') then return run(word) end
      vim.ui.input({ prompt = 'Revision: ', default = default }, function(rev)
        if rev and rev ~= '' then run(rev) end
      end)
    end
    -- show(<rev>) opens the commit itself; show(<rev>:%) opens this file as it was at <rev>.
    map('n', '<leader>go', function() with_rev('HEAD', gs.show) end, 'Open a commit')
    map('n', '<leader>gv', function() with_rev('HEAD~', function(rev) gs.show(rev .. ':%') end) end, 'This file at a revision')
    map('n', '<leader>gc', function() with_rev('HEAD~', gs.change_base) end, 'Compare signs against a revision')
    map('n', '<leader>gC', function() gs.reset_base() end, 'Compare signs against the index again')

    -- Display toggles, beside the other UI toggles. These are global: they apply to every git buffer.
    map('n', '<leader>ub', gs.toggle_current_line_blame, 'Toggle inline blame')
    map('n', '<leader>uW', gs.toggle_word_diff, 'Toggle word diff')
    map('n', '<leader>uL', gs.toggle_linehl, 'Toggle changed-line backgrounds')
    map('n', '<leader>uN', gs.toggle_numhl, 'Toggle changed-line numbers')
    map('n', '<leader>uG', gs.toggle_signs, 'Toggle git signs')
    map('n', '<leader>uD', gs.toggle_deleted, 'Toggle removed lines in place (deprecated upstream)')

    -- Hunk as a textobject, so dih discards a change and vih selects one.
    map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Select hunk')
  end,
})

-- [[ Merge view: who wrote each conflicting line ]]
-- In git mergetool's LOCAL and REMOTE panes, each line that differs between the panes ends with
-- the 8-character hash and author of the commit that last changed it. LOCAL is blamed at HEAD,
-- REMOTE at the commit being brought in (REBASE_HEAD, MERGE_HEAD, CHERRY_PICK_HEAD, REVERT_HEAD).
-- During a rebase REMOTE is your own commit, shown under its hash from before the rebase.
local function annotate_merge_side(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  local stem, side, ext = vim.fs.basename(name):match('^(.*)_(%u+)_%d+(.*)$') -- file_LOCAL_123.ext
  if side ~= 'LOCAL' and side ~= 'REMOTE' then return end
  local function git(...)
    local r = vim.system({ 'git', '-C', vim.fs.dirname(name), ... }, { text = true }):wait()
    return r.code == 0 and r.stdout or nil
  end
  local rev = side == 'LOCAL' and 'HEAD' or vim.iter({ 'REBASE_HEAD', 'MERGE_HEAD', 'CHERRY_PICK_HEAD', 'REVERT_HEAD' })
    :find(function(ref) return git('rev-parse', '-q', '--verify', ref) end)
  local out = rev and git('blame', '--porcelain', rev, '--', stem .. ext)
  if not out then return end
  local sha_at, author, sha = {}, {}, nil -- porcelain: "<sha> <orig> <final>" per line, author once
  for line in out:gmatch('[^\n]+') do
    local s, lnum = line:match('^(%x+) %d+ (%d+)')
    if s and #s == 40 then sha, sha_at[tonumber(lnum)] = s, s
    elseif sha and line:sub(1, 7) == 'author ' then author[sha] = author[sha] or line:sub(8) end
  end
  -- <leader>gb, as gitsigns' blame-line elsewhere: the full commit behind the line under the cursor.
  vim.keymap.set('n', '<leader>gb', function()
    local info = sha_at[vim.fn.line('.')] and git('show', '-s', '--format=fuller', '--abbrev-commit',
      '--abbrev=8', '--date=format:%Y-%m-%d %H:%M', sha_at[vim.fn.line('.')])
    if info then vim.lsp.util.open_floating_preview(vim.split(vim.trim(info), '\n'), 'git', { focus_id = 'merge-commit' }) end
  end, { buffer = buf, desc = 'Git: commit of this line (hash, author, committer, dates, message)' })
  local ns = vim.api.nvim_create_namespace('merge-blame')
  vim.api.nvim_buf_call(buf, function()
    for lnum, s in pairs(sha_at) do
      if vim.fn.diff_hlID(lnum, 1) ~= 0 then -- only lines that differ, i.e. the ones being merged
        vim.api.nvim_buf_set_extmark(buf, ns, lnum - 1, 0,
          { virt_text = { { ('  %s %s'):format(s:sub(1, 8), author[s] or '?'), 'Comment' } } })
      end
    end
  end)
end
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    if not vim.o.diff then return end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do annotate_merge_side(buf) end
  end,
})

-- [[ mini.nvim modules ]]
-- va) [V]isually select [A]round [)]paren, ci' [C]hange [I]nside [']quote, etc.
-- Uppercase F/C and lowercase o are backed by treesitter queries. They are deliberately not
-- af/ac: mini.ai already uses lowercase f for a function *call* and a for an argument, and
-- those keep working in files no parser handles. daF deletes a whole function definition.
local MiniAi = require('mini.ai')
local ai_ts = MiniAi.gen_spec.treesitter
require('mini.ai').setup({
  n_lines = 500,
  custom_textobjects = {
    F = ai_ts({ a = '@function.outer', i = '@function.inner' }), -- function/method definition
    C = ai_ts({ a = '@class.outer', i = '@class.inner' }),       -- class, module, struct
    o = ai_ts({                                                  -- block: if/case/for/while
      a = { '@conditional.outer', '@loop.outer' },
      i = { '@conditional.inner', '@loop.inner' },
    }),
  },
})
-- saiw) [S]urround [A]dd [I]nner [W]ord [)]Paren, sd' [S]urround [D]elete [']quotes
require('mini.surround').setup()
-- Minimal statusline
require('mini.statusline').setup({ use_icons = false })
-- The path is in the winbar (see laststatus above), so the statusline leaves it out.
MiniStatusline.section_filename = function() return '' end

-- Auto-close brackets and quotes, and make <BS> delete both halves of an empty pair.
require('mini.pairs').setup()

-- File-type markers for fzf-lua and oil. 'ascii' shows a letter instead of a glyph, because
-- no Nerd Font is installed; switch to 'glyph' after pointing the terminal at one.
require('mini.icons').setup({ style = 'ascii' })
MiniIcons.mock_nvim_web_devicons() -- lets plugins that ask for nvim-web-devicons use these instead

-- Close a buffer while leaving the window layout alone, which :bdelete does not do.
require('mini.bufremove').setup()
vim.keymap.set('n', '<leader>bd', function() require('mini.bufremove').delete(0, false) end, { desc = '[B]uffer [D]elete' })
vim.keymap.set('n', '<leader>bD', function() require('mini.bufremove').delete(0, true) end, { desc = '[B]uffer [D]elete, discard changes' })

-- Paint #rrggbb strings in their own colour; TODO/FIXME words are left to todo-comments later.
local hipatterns = require('mini.hipatterns')
hipatterns.setup({ highlighters = { hex_color = hipatterns.gen_highlighter.hex_color() } })

-- Underline other occurrences of the word under the cursor. The LSP document highlight does this
-- properly where a server is attached; this is purely textual, so it also covers files without
-- one. Same delay as 'updatetime' so the two appear together rather than in two steps.
require('mini.cursorword').setup({ delay = vim.o.updatetime })

-- Trailing whitespace, shown as a pastel pink block. It only marks normal buffers, never the line
-- being typed on, and disappears in insert mode, so it flags leftovers without nagging mid-edit.
require('mini.trailspace').setup()

-- A colorscheme reset wipes custom highlight groups, so re-apply on every ColorScheme as well as
-- now -- otherwise the pink survives until the first <leader>uc and then silently reverts.
local function set_trailspace_hl()
  vim.api.nvim_set_hl(0, 'MiniTrailspace', { bg = '#f5c2e7' })
end
set_trailspace_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('trailspace-colour', { clear = true }),
  callback = set_trailspace_hl,
})

-- Strip them: <leader>cw, or :TrimWhitespace when a command is easier to reach for.
vim.keymap.set('n', '<leader>cw', MiniTrailspace.trim, { desc = '[C]lean trailing [W]hitespace' })
vim.api.nvim_create_user_command('TrimWhitespace', function() MiniTrailspace.trim() end,
  { desc = 'Remove trailing whitespace from every line in this buffer' })

-- Toggle the highlight. Flipping the flag alone only takes effect at the next buffer event, so
-- highlight/unhighlight is called directly to make it immediate.
vim.keymap.set('n', '<leader>uw', function()
  vim.g.minitrailspace_disable = not vim.g.minitrailspace_disable
  if vim.g.minitrailspace_disable then MiniTrailspace.unhighlight() else MiniTrailspace.highlight() end
  vim.notify('Trailing whitespace highlight: ' .. (vim.g.minitrailspace_disable and 'off' or 'on'))
end, { desc = 'Toggle trailing [W]hitespace highlight' })

-- NOTE: mini.move, mini.splitjoin and mini.bracketed were deliberately left out. They were
-- enabled once and removed again: each adds mappings that are easy to forget you have, and
-- ö/ä stays easier to reason about when everything under it comes from Neovim itself,
-- gitsigns or treesitter. Re-enabling any of them is a single setup() call.

-- [[ Treesitter: syntax highlighting + indentation ]]
local ts_parsers = {
  'bash',
  'diff',
  'html',
  'markdown',
  'markdown_inline',
  'query',
  'vim',
  'vimdoc',
  'bicep',
  'c',
  'c_sharp',
  'cpp',
  'css',
  'eex', -- HEEx templates embed EEx, treesitter needs both for correct injections
  'elixir',
  'embedded_template', -- embedded_template = ERB, for Rails views
  'erlang',
  'heex',
  'javascript',
  'lua',
  'luadoc',
  'python',
  'ruby',
  'rust',
  'typescript',
}
require('nvim-treesitter').install(ts_parsers)

-- HEEx files aren't detected by Neovim's built-in filetype rules by default;
-- without this, elixirls and the heex treesitter parser never attach.
vim.filetype.add({ extension = { heex = 'heex' } })

---@param buf integer
---@param language string
local function treesitter_try_attach(buf, language)
  if not vim.treesitter.language.add(language) then return end
  vim.treesitter.start(buf, language)
  local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil
  if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
end

local ts_available = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local buf, filetype = args.buf, args.match
    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end
    local ts_installed = require('nvim-treesitter').get_installed('parsers')
    if vim.tbl_contains(ts_installed, language) then
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(ts_available, language) then
      require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
    else
      treesitter_try_attach(buf, language)
    end
  end,
})

-- [[ Treesitter textobjects: move between and swap syntax nodes ]]
-- Selection (daF, cio, ...) is handled by mini.ai above; this half covers jumping and reordering.
require('nvim-treesitter-textobjects').setup({
  move = { set_jumps = true }, -- record each jump so <C-o> walks back out of them
})

local ts_move = require('nvim-treesitter-textobjects.move')
local ts_swap = require('nvim-treesitter-textobjects.swap')
local ts_repeat = require('nvim-treesitter-textobjects.repeatable_move')

-- ]m/[m jump to the start of the next/previous function, ]M/[M to its end (so äm/öm on this layout).
-- Neovim's built-in ]m only understands brace languages; going through the parser makes it work
-- in Elixir, Ruby and Python too. Wrapped so the jump can be repeated with ; and ,.
local function move_map(key, move_fn, capture, desc)
  local repeatable = ts_repeat.make_repeatable_move(move_fn)
  vim.keymap.set({ 'n', 'x', 'o' }, key, function() repeatable(capture, 'textobjects') end, { desc = desc })
end
move_map(']m', ts_move.goto_next_start, '@function.outer', 'Next function start')
move_map('[m', ts_move.goto_previous_start, '@function.outer', 'Prev function start')
move_map(']M', ts_move.goto_next_end, '@function.outer', 'Next function end')
move_map('[M', ts_move.goto_previous_end, '@function.outer', 'Prev function end')

-- ; and , now repeat the last treesitter jump *or* the last f/F/t/T, whichever came last.
-- The four expr mappings below are what keep plain f/t repeatable; without them ; would only
-- know about treesitter moves. Nothing is lost -- this is a superset of the default behaviour.
vim.keymap.set({ 'n', 'x', 'o' }, ';', ts_repeat.repeat_last_move_next, { desc = 'Repeat move forward' })
vim.keymap.set({ 'n', 'x', 'o' }, ',', ts_repeat.repeat_last_move_previous, { desc = 'Repeat move backward' })
vim.keymap.set({ 'n', 'x', 'o' }, 'f', ts_repeat.builtin_f_expr, { expr = true })
vim.keymap.set({ 'n', 'x', 'o' }, 'F', ts_repeat.builtin_F_expr, { expr = true })
vim.keymap.set({ 'n', 'x', 'o' }, 't', ts_repeat.builtin_t_expr, { expr = true })
vim.keymap.set({ 'n', 'x', 'o' }, 'T', ts_repeat.builtin_T_expr, { expr = true })

-- Reorder function parameters in place, without a cut-and-paste round trip.
vim.keymap.set('n', '<leader>ca', function() ts_swap.swap_next('@parameter.inner') end, { desc = '[C]ode swap [A]rg next' })
vim.keymap.set('n', '<leader>cA', function() ts_swap.swap_previous('@parameter.inner') end, { desc = '[C]ode swap [A]rg prev' })

-- Keep the closing tag in step with the opening one while typing (html, jsx, tsx, heex, xml).
require('nvim-ts-autotag').setup({})

-- [[ Autocomplete + snippets: text prediction as you type ]]
-- No snippet engine is configured: blink's default preset expands through Neovim's own
-- vim.snippet, and its snippets source finds friendly-snippets on the runtimepath by itself.
require('blink.cmp').setup({
  -- <C-y> accept, <C-n>/<C-p> select, <C-space> open/docs, <Tab>/<S-Tab> jump between
  -- the placeholders of an expanded snippet, <C-k> signature help.
  keymap = { preset = 'default' },
  completion = {
    -- A calmer default; <C-space> shows the documentation when it is actually wanted.
    documentation = { auto_show = false },
  },
  -- 'buffer' completes words already present in open buffers. It is blink's own default and
  -- is the only source that does anything in a filetype with no LSP, such as Erlang here.
  sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
  fuzzy = { implementation = 'lua' },
  signature = { enabled = true },
  -- Completion in : and / is already on by blink's own default, driven by <Tab>. Its menu is
  -- deliberately left on press rather than auto-showing, so typing a command is never intercepted.
})

-- [[ LSP: navigation, hover, diagnostics for each language ]]
-- [x] C             -> clangd
-- [x] C++           -> clangd
-- [x] Python        -> pyright
-- [x] Ruby          -> ruby_lsp
-- [x] Elixir        -> elixirls
-- [x] C#            -> csharp_ls
-- [~] Erlang        -> elp, on Linux and WSL only
--     NOTE: erlang_ls is unmaintained and its replacement, elp, ships prebuilt
--     binaries for macOS/Linux only -- no Windows binary, and building from
--     source needs `sbt`/Scala for a sub-component. So elp is enabled when
--     has('win32') is 0, which covers both WSL and a plain Linux install.
--     On native Windows there is still no server; treesitter keeps the
--     syntax highlighting and <leader>st keeps symbol search working.
-- [x] Ruby on Rails -> ruby_lsp (same server as Ruby)
-- [ ] Add the 'ruby-lsp-rails' gem to the project for Rails-aware features
-- [x] Rust          -> rust_analyzer (with clippy as the check command)
-- [x] Lua           -> lua_ls
-- [~] QML/Quickshell -> qmlls, when Qt's language server is on PATH
-- [x] HTML          -> html
-- [x] CSS           -> cssls
-- [x] JavaScript    -> ts_ls (+ eslint for lint diagnostics/code actions)
-- [x] TypeScript    -> ts_ls (+ eslint for lint diagnostics/code actions)
-- [x] Bicep         -> bicep
-- [x] HEEx          -> elixirls (same server as Elixir; handles .heex via its
--     filetypes list, see vim.filetype.add above for HEEx detection)

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end
    -- Neovim maps grn/gra/gri/grr/grt/grx/gO globally and K/<C-s> on attach; grd is the gap.
    map('grd', vim.lsp.buf.definition, '[G]oto [D]efinition')

    local client = vim.lsp.get_client_by_id(event.data.client_id)

    -- Underline the other references to the symbol under the cursor while it rests there.
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local hl = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = hl,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = hl,
        callback = vim.lsp.buf.clear_references,
      })
    end

    -- Inlay hints are off by default; toggle them for this buffer alone, under the UI prefix.
    -- Both calls must carry the same filter. enable() without one sets the global state and
    -- walks every loaded buffer, so reading one buffer's state and then writing globally would
    -- toggle hints everywhere -- and per-buffer enables never update the global flag, so the
    -- two can disagree.
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      local filter = { bufnr = event.buf }
      map('<leader>uh', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
      end, 'Toggle inlay [H]ints')
    end
  end,
})

---@type table<string, vim.lsp.Config>
local servers = {
  clangd = {},      -- C, C++
  pyright = { -- Python
    -- Use the project's own virtualenv (uv's .venv), so imports of its packages resolve
    on_init = function(client)
      local python = client.root_dir and (client.root_dir .. '/.venv/bin/python')
      if python and vim.uv.fs_stat(python) then
        client.settings = vim.tbl_deep_extend('force', client.settings or {}, { python = { pythonPath = python } })
        client:notify('workspace/didChangeConfiguration', { settings = client.settings })
      end
    end,
  },
  ruby_lsp = {},    -- Ruby, Ruby on Rails
  elixirls = {},    -- Elixir
  csharp_ls = {},   -- C#
  html = {},   -- HTML
  cssls = {},  -- CSS
  ts_ls = {},  -- JavaScript, TypeScript
  eslint = {
    -- Runs the project's own local ESLint config; provides lint diagnostics
    -- and a code action to auto-fix everything ESLint can fix.
    settings = { workingDirectories = { mode = 'auto' } },
  },
  bicep = {}, -- Azure Bicep
  rust_analyzer = {
    settings = {
      ['rust-analyzer'] = {
        check = { command = 'clippy' }, -- run clippy instead of plain `cargo check`
      },
    },
  },
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false -- formatting done by stylua instead
    end,
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        -- Tell lua_ls that `vim` is a real global (it's injected by Neovim's
        -- runtime, not something lua_ls can infer on its own), and point it
        -- at Neovim's own Lua API definitions so completion/hover work too.
        diagnostics = { globals = { 'vim' } },
        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
        format = { enable = false },
      },
    },
  },
}

-- Erlang: elp ships prebuilt binaries for Linux and macOS only, so it is enabled everywhere
-- except native Windows. Under WSL this counts as Linux, which is exactly where the gap closes.
-- Adding it to `servers` is enough for mason-tool-installer to install it too.
if vim.fn.has('win32') == 0 then
  servers.elp = {} -- Erlang
end

require('mason').setup({})

local ensure_installed = vim.tbl_keys(servers)
vim.list_extend(ensure_installed, {
  'stylua',        -- Lua formatter
  'ruff',          -- Python linter + formatter
  'rubocop',       -- Ruby linter + formatter
  'stylelint',     -- CSS linter
  'prettierd',     -- JS/TS/JSON/YAML/HTML/CSS/Markdown formatter (daemon)
  'prettier',      -- same, used when the daemon is not running
  'clang-format',  -- C/C++ formatter (mason spells it with a hyphen, conform with an underscore)
  'shfmt',         -- shell script formatter
  'debugpy',       -- Python debug adapter (nvim-dap)
  'codelldb',      -- C/C++/Rust debug adapter (nvim-dap)
  'netcoredbg',    -- C# debug adapter (nvim-dap)
  -- NOTE: Elixir's `credo` isn't a standalone Mason-installable binary -- it's
  -- added as a project dependency instead (e.g. via `mix.exs`). LSP
  -- diagnostics from elixirls still work without it.
})
require('mason-tool-installer').setup({ ensure_installed = ensure_installed })

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

-- Use Qt's system-provided QML server and prefer the Quickshell project root for its generated import paths.
local qmlls = vim.fn.exepath('qmlls')
if qmlls == '' then qmlls = vim.fn.exepath('qmlls6') end
if qmlls ~= '' then
  vim.lsp.config('qmlls', {
    cmd = { qmlls },
    root_markers = { { '.qmlls.ini', 'shell.qml' }, 'CMakeLists.txt', '.git' },
  })
  vim.lsp.enable('qmlls')
end

-- [[ Formatting ]]
-- prettierd is a background daemon producing the same output as prettier, without paying
-- node's startup cost on every format; prettier is the fallback if the daemon is unavailable.
local prettier = { 'prettierd', 'prettier', stop_after_first = true }

-- Off by default, so saving never reformats a file behind your back. <leader>uf turns it on
-- for the session; <leader>f formats on demand regardless.
vim.g.format_on_save = false

require('conform').setup({
  notify_on_error = false,
  default_format_opts = { lsp_format = 'fallback' }, -- filetypes absent below fall back to the LSP
  format_on_save = function()
    if not vim.g.format_on_save then return end
    return { timeout_ms = 1000, lsp_format = 'fallback' }
  end,
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'ruff_format' },
    ruby = { 'rubocop' },
    rust = { 'rustfmt' },   -- requires `rustup component add rustfmt`
    elixir = { 'mix' },     -- `mix format` ships with Elixir, so mason has nothing to install
    heex = { 'mix' },
    eex = { 'mix' },
    c = { 'clang_format' },
    cpp = { 'clang_format' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    json = prettier,
    jsonc = prettier,
    yaml = prettier,
    html = prettier,
    css = prettier,
    scss = prettier,
    markdown = prettier,
  },
})

-- 'x' rather than 'v': 'v' also covers select mode, where Space+f typed over a snippet placeholder
-- would format the buffer instead of inserting the text.
vim.keymap.set({ 'n', 'x' }, '<leader>f', function() require('conform').format({ async = true }) end, { desc = '[F]ormat buffer' })

-- [[ Commit messages: <leader>f wraps the body at 72 columns ]]
-- Neovim's gitcommit ftplugin already sets textwidth=72, git's convention (`git log` indents the
-- body by 4, so 72 stays inside 80 columns), wraps while typing and knows "- " / "1. " list items.
-- conform has no formatter for commit messages, so here <leader>f reflows each body paragraph with
-- gq instead. Untouched: the subject, comment lines, code indented by a tab or 4 spaces, a closing
-- "Key: value" trailer paragraph (Signed-off-by: ...), and all below `git commit -v`'s scissors line.
local function wrap_commit_message()
  local lines, cc = vim.api.nvim_buf_get_lines(0, 0, -1, false), vim.pesc(vim.bo.commentstring:sub(1, 1))
  local function wrappable(l) return l ~= nil and l ~= '' and not l:match('^' .. cc) and not l:match('^\t') and not l:match('^    ') end
  local last = #lines
  for i, l in ipairs(lines) do if l:match('^' .. cc .. ' %-+ >8 %-+$') then last = i - 1; break end end
  local view, b = vim.fn.winsaveview(), last
  while b >= 2 do -- bottom-up, so reflowing one paragraph never shifts the ones still to do
    if wrappable(lines[b]) then
      local a = b
      while a > 2 and wrappable(lines[a - 1]) do a = a - 1 end
      local trailers = vim.iter({ unpack(lines, a, b) }):all(function(l) return l:match('^[%w-]+: %S') ~= nil end)
      if not trailers then vim.cmd(('silent keepjumps normal! %dGgq%dG'):format(a, b)) end
      b = a - 1
    else
      b = b - 1
    end
  end
  vim.fn.winrestview(view)
end
vim.api.nvim_create_autocmd('FileType', { pattern = 'gitcommit', callback = function(ev)
  vim.keymap.set('n', '<leader>f', wrap_commit_message, { buffer = ev.buf, desc = '[F]ormat: wrap the message body at 72' })
  vim.keymap.set('x', '<leader>f', 'gq', { buffer = ev.buf, desc = '[F]ormat: wrap the selection at 72' })
end })

-- Reveal tabs and trailing whitespace when reviewing. 'list' is window-local, so this toggles
-- the current window alone; a split inherits whatever the window it was split from had.
vim.keymap.set('n', '<leader>ul', function()
  vim.wo.list = not vim.wo.list
end, { desc = 'Toggle invisible characters' })

-- Session-only toggle: it is deliberately not persisted, so a new session starts off again.
vim.keymap.set('n', '<leader>uf', function()
  vim.g.format_on_save = not vim.g.format_on_save
  vim.notify('Format on save: ' .. (vim.g.format_on_save and 'on' or 'off'))
end, { desc = 'Toggle [F]ormat on save' })

-- Neovim's built-in undo tree (an opt-in package, not a plugin): every earlier state, undone branches too.
vim.cmd.packadd('nvim.undotree')
vim.keymap.set('n', '<leader>uu', '<cmd>Undotree<CR>', { desc = '[U]ndo tree (toggle)' })

-- [[ Linting: style/lint rules beyond what the LSP flags ]]
-- NOTE: JS/TS linting comes from the `eslint` LSP server above (surfaces as
-- diagnostics automatically) -- no nvim-lint entry needed for those.
require('lint').linters_by_ft = {
  python = { 'ruff' },
  ruby = { 'rubocop' },
  css = { 'stylelint' }, -- requires a project-local stylelint config to do anything
}
vim.api.nvim_create_autocmd({ 'BufWritePost' }, {
  callback = function() require('lint').try_lint() end,
})

-- [[ Debugging: nvim-dap ]]
-- The adapters are mason packages (ensure_installed above). handlers gives each installed one
-- mason-nvim-dap's ready-made adapter and launch configuration, as soon as it is installed:
-- Python (debugpy), C/C++/Rust (codelldb), C# (netcoredbg), and Elixir through elixir-ls, which
-- is already there as the language server. nvim-dap also reads a project's .vscode/launch.json.
-- JS/TS, Ruby and Erlang have no adapter configured.
require('mason-nvim-dap').setup({
  handlers = {
    -- Elixir's launch configuration asks for an adapter named mix_task, but the default handler
    -- registers it as 'elixir' and with no filetype, so without this nothing is set up.
    elixir = function(config)
      config.name, config.filetypes = 'mix_task', { 'elixir' }
      config.adapters = require('mason-nvim-dap.mappings.adapters').mix_task
      require('mason-nvim-dap').default_setup(config)
    end,
    -- On Windows debugpy never answers when spawned detached (nvim-dap's default); mason-nvim-dap
    -- already turns that off for codelldb and netcoredbg there, but not for Python.
    python = function(config)
      if vim.fn.has('win32') == 1 then config.adapters.options = { detached = false } end
      require('mason-nvim-dap').default_setup(config)
    end,
  },
})
local dap = require('dap')

-- F-keys as in VS Code. Windows Terminal keeps F11 for fullscreen, so <leader>D has every step too.
vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: start / continue' })
vim.keymap.set('n', '<F9>', dap.toggle_breakpoint, { desc = 'Debug: toggle breakpoint' })
vim.keymap.set('n', '<F10>', dap.step_over, { desc = 'Debug: step over' })
vim.keymap.set('n', '<F11>', dap.step_into, { desc = 'Debug: step into' })
vim.keymap.set('n', '<F12>', dap.step_out, { desc = 'Debug: step out' })
vim.keymap.set('n', '<leader>Dc', dap.continue, { desc = 'Debug: start / [C]ontinue' })
vim.keymap.set('n', '<leader>Db', dap.toggle_breakpoint, { desc = 'Debug: toggle [B]reakpoint' })
vim.keymap.set('n', '<leader>DB', function() dap.set_breakpoint(vim.fn.input('Condition: ')) end,
  { desc = 'Debug: conditional [B]reakpoint' })
vim.keymap.set('n', '<leader>Dn', dap.step_over, { desc = 'Debug: step over ([N]ext line)' })
vim.keymap.set('n', '<leader>Di', dap.step_into, { desc = 'Debug: step [I]nto' })
vim.keymap.set('n', '<leader>Do', dap.step_out, { desc = 'Debug: step [O]ut' })
vim.keymap.set('n', '<leader>Dl', dap.run_last, { desc = 'Debug: run [L]ast again' })
vim.keymap.set('n', '<leader>Dt', dap.terminate, { desc = 'Debug: [T]erminate' })
vim.keymap.set('n', '<leader>Dr', dap.repl.toggle, { desc = 'Debug: [R]EPL' })

-- The panel opens when a session starts and closes when the last one ends; <leader>Dv in between.
-- virtual_text shows each variable's current value inline, next to the code, while paused.
require('dap-view').setup({ auto_toggle = true, virtual_text = { enabled = true } })
vim.keymap.set('n', '<leader>Dv', function() require('dap-view').toggle() end, { desc = 'Debug: [V]iew panel' })

-- [[ Tests: vim-test ]]
-- It already knows each language's runner (pytest, cargo test, mix test, rspec/minitest, dotnet
-- test, jest/vitest, rebar3 eunit/ct, ctest, busted), so there are no adapters to install.
-- neovim_sticky types the command into one terminal split that is reused for every run and stays
-- open afterwards; reopen_window brings that split back if it was closed in between.
vim.g['test#strategy'] = 'neovim_sticky'
vim.g['test#neovim_sticky#reopen_window'] = 1
vim.keymap.set('n', '<leader>Tn', '<cmd>TestNearest<CR>', { desc = '[T]est [N]earest' })
vim.keymap.set('n', '<leader>Tf', '<cmd>TestFile<CR>', { desc = '[T]est [F]ile' })
vim.keymap.set('n', '<leader>Ta', '<cmd>TestSuite<CR>', { desc = '[T]est [A]ll: the whole suite' })
vim.keymap.set('n', '<leader>Tl', '<cmd>TestLast<CR>', { desc = '[T]est [L]ast again' })
vim.keymap.set('n', '<leader>Tv', '<cmd>TestVisit<CR>', { desc = '[T]est [V]isit the last test file' })

-- [[ Donut ]]
-- A spinning ASCII donut, on demand with :Donut. Any keypress dismisses it.
-- timeout is in *seconds* despite what the README implies, and 300 would turn this into a
-- screensaver that takes over every window after five minutes idle. Set to 0 so it only ever
-- appears when asked; change it back to 300 if the screensaver is what you want.
require('donut').setup({ timeout = 0 })

-- The modeline below applies to this file only, and stays at 2 to match how init.lua
-- is already indented; the global default set near the top is 4. See `:help modeline`.
-- vim: ts=2 sts=2 sw=2 et
