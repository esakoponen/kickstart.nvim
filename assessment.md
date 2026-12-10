## Overall assessment

**Keep the architecture, but reduce the learning surface.**

This is already a strong configuration.

It has clear comments, sensible defaults, coherent keymap groups, native
package management, and a clean separation between completion, LSP,
formatting, and linting. The leader and option setup is especially easy to
follow. 

The configuration is not bloated. The issue is **cognitive complexity**:

* 22 plugin repositories.
* Numerous custom motions and text objects.
* Several automatic installation mechanisms.
* Session management, theme persistence, advanced Git actions, syntax-node
  swapping, bracket cycling, snippets, and formatting toggles all introduced
  at once.

That makes it powerful, but not quite beginner-minimal.
The advanced `mini.nvim` modules and Treesitter text-object layer account
for a substantial part of this complexity.  

As of August 10, 2026, Neovim 0.13 is still the development/nightly line;
0.12.4 is the current stable release. Using 0.13 is reasonable here, but it
makes plugin pinning and the native package lockfile particularly important.
I would **keep `vim.pack` rather than replacing it with lazy.nvim**,
commit the generated lockfile, and update plugins deliberately. ([GitHub][1])

My recommended direction is:

> Keep the native architecture and core tools; remove LuaSnip and Treesitter textobjects;
trim several `mini.nvim` modules; choose one theme; make sessions,
indent guessing, and autotagging optional; add no new plugins yet.

---

# Fix these first

## 1. Clean up the save-and-source mapping

This mapping contains a literal space after the first `<CR>`:

```lua
vim.keymap.set('n', '<leader>o', ':update<CR> :source<CR>')
```

That space is interpreted as a normal-mode command before `:source` begins.
It is harmless most of the time, but can move the cursor one character and is unnecessary.
The mapping also lacks a description even though the configuration relies heavily on which-key descriptions. 

Neovim 0.13 supports sourcing the current buffer with `:source` and no filename. ([GitHub][2])

Use:

```lua
vim.keymap.set('n', '<leader>o', '<cmd>update<CR><cmd>source<CR>', {
  desc = 'Save and source current buffer',
})
```

For a more consistent key hierarchy, I would move it under the existing Config group:

```lua
vim.keymap.set('n', '<leader>rr', '<cmd>update<CR><cmd>source<CR>', {
  desc = '[R]eload current Lua/Vim buffer',
})
```

That pairs naturally with `<leader>rc` for editing the configuration.

Also add descriptions to the other undocumented leader mappings:

```lua
vim.keymap.set('n', '<leader>w', '<cmd>write<CR>', {
  desc = '[W]rite buffer',
})

vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, {
  desc = 'Open diagnostic float',
})

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, {
  desc = 'Diagnostics to location list',
})
```

The comment above `<leader>q` says “quickfix list,” but `setloclist()` creates
a **location list**. The later which-key comment correctly calls it a location
list, so I would fix the earlier comment rather than change the function.  

---

## 2. Make the inlay-hint toggle genuinely buffer-local

The comment says inlay hints are toggled per buffer, and the enabled state is
checked with a buffer filter. However, `enable()` is called without that filter,
so it changes the global state. 

Use the same filter for both operations:

```lua
if client and client:supports_method('textDocument/inlayHint', event.buf) then
  local filter = { bufnr = event.buf }

  map('<leader>uh', function()
    vim.lsp.inlay_hint.enable(
      not vim.lsp.inlay_hint.is_enabled(filter),
      filter
    )
  end, 'Toggle inlay [H]ints')
end
```

The current API takes the buffer/client filter as the second argument to `enable()`. ([GitHub][3])

---

## 3. Choose one Treesitter installation strategy

You currently have two overlapping mechanisms:

1. Install a fixed parser list at startup.
2. Install any missing available parser when a matching filetype opens.

The on-demand system is clever, but it means opening an unfamiliar filetype
can suddenly start a network/download/build operation. It can also overlap
with the fixed-list installation; duplicate concurrent installation requests
have caused races in the rewritten Treesitter installer. ([GitHub][4])

For a predictable beginner setup, I recommend:

* Keep a fixed `ts_parsers` allowlist.
* Add only languages you actively use.
* Attach a parser when installed.
* Do not automatically install arbitrary available parsers on `FileType`.

For example, keep `treesitter_try_attach()` but simplify the autocmd:

```lua
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local language = vim.treesitter.language.get_lang(args.match)
    if language then
      treesitter_try_attach(args.buf, language)
    end
  end,
})
```

Then expand `ts_parsers` explicitly when needed. Since the formatter
configuration includes them, likely candidates are:

```lua
'tsx',
'json',
'jsonc',
'yaml',
'toml',
```

Only add the ones you actually edit.

Your use of the Treesitter `main` branch is otherwise appropriate for 0.13.
It is the rewritten API and requires manual attachment like your configuration
does. Treesitter indentation is still documented as experimental, so disabling
its `indentexpr` is reasonable if a language begins indenting unpredictably. ([GitHub][5])

---

## 4. Update the HEEx assumptions

Current Neovim 0.13 nightly includes built-in `.heex` filetype detection. After confirming that `:set filetype?` shows `heex`, the custom rule can be removed:

```lua
vim.filetype.add({ extension = { heex = 'heex' } })
```

 ([GitHub][6])

Also, `nvim-ts-autotag` does not currently list HEEx among its supported filetypes, and its HEEx support request was closed without implementation. Therefore, this comment is inaccurate:

```lua
-- Close </div> as soon as <div> is typed, in HTML/JSX/HEEx
```

Keep the plugin for HTML, JSX, and TSX, but do not expect it to handle HEEx reliably.   ([GitHub][7])

---

## 5. Re-test ELP instead of keeping the old Windows conclusion

The Erlang section contains a very specific conclusion that ELP is not usable on native Windows. 

That note should be revisited. Current official ELP Neovim instructions recommend installation through Mason, and the project continues to publish active releases in 2026. The official text still does not give enough evidence to promise that every native-Windows setup works, so the correct approach is to try it rather than assert either outcome. ([WhatsApp][8])

A reasonable test configuration is:

```lua
elp = {},
```

Then run:

```vim
:MasonInstall elp
```

Keep it disabled only when the installation or server startup actually fails on your machine.

---

# Plugin recommendations

| Plugin or group               | Recommendation                   | Reason                                                                                                                                                           |
| ----------------------------- | -------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `vim.pack`                    | **Keep**                         | It is the most transparent option on Neovim 0.13. Do not introduce a second plugin-manager abstraction. Commit the lockfile.                                     |
| One colorscheme               | **Keep one**                     | Two themes, a picker, an autocmd, and persistent theme state are pleasant but not minimal. Pick Tokyo Night or Catppuccin and remove the other.                  |
| `which-key.nvim`              | **Keep**                         | One of the most valuable beginner plugins because it turns leader mappings into a discoverable menu.                                                             |
| `fzf-lua`                     | **Keep**                         | Covers files, grep, buffers, help, diagnostics, Git, and commands without needing Telescope extensions.                                                          |
| `oil.nvim`                    | **Keep**                         | The editable-directory model is simple and pairs well with `-`. Do not add Neo-tree beside it.                                                                   |
| `gitsigns.nvim`               | **Keep, trim mappings**          | Excellent visual Git integration. Initially expose navigation, stage/reset, and preview; postpone blame and whole-buffer operations.                             |
| `mini.nvim`                   | **Keep, reduce enabled modules** | Gives several excellent small tools from one repository, but you currently enable too many concepts at once.                                                     |
| `nvim-treesitter`             | **Keep**                         | Valuable syntax parsing and highlighting; simplify the installation policy.                                                                                      |
| `nvim-treesitter-textobjects` | **Remove initially**             | Adds custom captures, four syntax motions, parameter swapping, and overrides for `f/F/t/T/;/,`. Powerful, but too much before core motions are familiar.         |
| `blink.cmp`                   | **Keep**                         | Modern completion with a relatively small configuration. Do not replace it with `nvim-cmp`.                                                                      |
| `friendly-snippets`           | **Keep**                         | Useful beginner-friendly snippets with little configuration.                                                                                                     |
| `LuaSnip`                     | **Remove**                       | You are not defining custom LuaSnip snippets or using its advanced features. Blink supports native `vim.snippet` and can load friendly-snippets without LuaSnip. |
| `nvim-lspconfig`              | **Keep**                         | Your native `vim.lsp.config()` and `vim.lsp.enable()` approach is the correct modern architecture.                                                               |
| Mason stack                   | **Keep**                         | Convenient for a multi-language Windows installation. Clarify why `mason-lspconfig` is present even though it has no visible `setup()` call.                     |
| `conform.nvim`                | **Keep**                         | Clear, explicit formatter selection and a calm opt-in format-on-save policy.                                                                                     |
| `nvim-lint`                   | **Keep**                         | Complements LSP diagnostics cleanly. Remove a linter only when it duplicates a language server’s diagnostics.                                                    |
| `zen-mode.nvim`               | **Keep**                         | Directly supports the intended workflow and is purely opt-in.                                                                                                    |
| `persistence.nvim`            | **Optional**                     | Useful, but sessions are not essential for learning Neovim. Remove it until reopening project state becomes a recurring need.                                    |
| `guess-indent.nvim`           | **Conditional**                  | Keep for arbitrary legacy files. Remove when your projects consistently use `.editorconfig`, which Neovim supports through its built-in runtime.                 |
| `nvim-ts-autotag`             | **Conditional**                  | Keep for regular HTML/JSX/TSX work; remove when it was primarily installed for HEEx.                                                                             |

The current plugin declarations are concentrated in one readable block, which is good. 

---

## Remove LuaSnip, not snippets

Current stack loads LuaSnip, loads VS Code snippets through LuaSnip, and tells Blink to use the LuaSnip adapter. 

Blink now works directly with Neovim’s native snippet API and automatically
integrates friendly-snippets. With native `vim.lsp.config()`, Blink also
supplies completion capabilities without requiring `cmp-nvim-lsp`. ([GitHub][9])

See https://github.com/Saghen/blink.cmp/blob/main/doc/configuration/snippets.md

Remove:

```lua
{ src = 'https://github.com/L3MON4D3/LuaSnip', version = vim.version.range('2.*') },
```

and:

```lua
require('luasnip').setup({})
require('luasnip.loaders.from_vscode').lazy_load()
```

Then simplify Blink:

```lua
require('blink.cmp').setup({
  keymap = { preset = 'default' },

  completion = {
    -- A calmer default. Documentation remains available on demand.
    documentation = { auto_show = false },
  },

  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },

  fuzzy = { implementation = 'lua' },
  signature = { enabled = true },
})
```

Keeping documentation auto-show enabled is defensible, but the 200 ms popup is visually busy for a zen-oriented configuration.

---

## Remove Treesitter textobjects initially

This is the clearest simplification opportunity.

The current setup adds:

* Custom function, class, and block textobjects.
* Function start/end motions.
* Parameter swapping.
* Repeat integration.
* Overrides for `f`, `F`, `t`, `T`, `;`, and `,`.

 

These features are valuable for an experienced user, but they make it harder for a beginner to distinguish native Vim behavior from plugin behavior.

Remove `nvim-treesitter-textobjects`, delete the corresponding movement/swap section, and start `mini.ai` without the custom Treesitter objects:

```lua
require('mini.ai').setup({
  n_lines = 500,
})
```

The default `mini.ai` textobjects are already powerful. Add syntax-aware function/class objects back only after there is a concrete need.

---

## Trim `mini.nvim` modules rather than removing `mini.nvim`

### Keep

```lua
mini.ai
mini.surround
mini.statusline
mini.pairs
mini.icons
mini.bufremove
```

These provide a strong core:

* Better text objects.
* Surround editing.
* Minimal statusline.
* Automatic pairs.
* Icon compatibility.
* Correct buffer removal without destroying the window layout.

### Postpone

Remove these plugins:

```lua
mini.move
mini.splitjoin
mini.bracketed
```

These add many behaviors that are easy to forget:

* Alt-based line movement.
* Argument-list splitting/joining.
* Cycling conflict markers, files, indentation levels, jumps, old files, undo states, windows, and yanks.

This does not reduce repository count because all modules live in `mini.nvim`,
but it substantially reduces the number of things a beginner must understand.

`mini.hipatterns` can remain when you often edit colors; otherwise it is another easy removal.

---

# Beginner and zen ergonomics

## Do not punish the learner for using arrow keys

The four arrow mappings produce reprimanding messages. 

Remove them.

A beginner will gradually prefer `hjkl`, word motions, search, counts, and text objects because they are faster—not because the fallback keys have been disabled. Keeping arrows also helps with accessibility, unfamiliar keyboards, and occasional precision movement.

Similarly, I would remove:

```lua
vim.opt.mouse = ''
```

The mouse can remain an emergency escape hatch without becoming the main editing method. Disabling it does not make the rest of the setup more minimal; it merely removes a recovery tool. 

---

## Make invisible characters optional

`list` is permanently enabled, so tabs, trailing spaces, and non-breaking spaces are always visible. That is useful for code review, but creates constant visual texture. 

For a calmer default:

```lua
vim.opt.list = false

vim.keymap.set('n', '<leader>ul', function()
  vim.wo.list = not vim.wo.list
end, {
  desc = 'Toggle invisible characters',
})
```

This preserves the capability without displaying it continuously.

---

## Make Zen mode actually hide all editing chrome

Current Zen mode hides line numbers and the sign column, but leaves list characters and the cursor-line highlight visible. 

I would use:

```lua
require('zen-mode').setup({
  window = {
    width = 100,
    options = {
      number = false,
      relativenumber = false,
      signcolumn = 'no',
      list = false,
      cursorline = false,
      foldcolumn = '0',
    },
  },
})
```

That better matches the “one centered column, just the text” description.

---

## Restore wrapping for prose

Global `wrap = false` is sensible for code, but awkward for Markdown, commit messages, and plain text. 

Use filetype-local prose settings:

```lua
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'text', 'gitcommit' },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.list = false
  end,
})
```

This produces a much more pleasant writing mode without changing code buffers.

---

## Keep format-on-save disabled by default

This part is very well judged:

* Formatting is always available on demand.
* Automatic formatting is opt-in.
* The toggle resets each session.
* Filetypes and fallbacks are explicit.

For a beginner, invisible save-time modifications can be confusing. I would keep this exactly as designed.

The lint-on-save configuration is also calm and predictable. One caveat: if Ruby LSP and RuboCop begin reporting the same diagnostics, remove the Ruby entry from `nvim-lint` rather than adding filtering machinery. 

---

# Keep the LSP architecture

The LSP section is modern and does not need another abstraction:

```lua
vim.lsp.config(name, server)
vim.lsp.enable(name)
```
This is preferable to adding a large LSP wrapper. The built-in Neovim LSP mappings cover most common actions, and your custom `grd` fills the definition-mapping gap cleanly.  ([Neovim][10])

Keep:

* `nvim-lspconfig`
* `mason.nvim`
* `mason-lspconfig.nvim`
* `mason-tool-installer.nvim`

`mason-lspconfig` may look unused because there is no explicit `setup()` call, but Mason Tool Installer can use its mappings to translate lspconfig server names into Mason package names. Add a comment explaining that so future-you does not remove it accidentally. ([GitHub][11])

One important minimality principle is to prune the `servers` and `ensure_installed` lists to languages you actually use. Installing and maintaining C, C++, C#, Python, Ruby, Elixir, Erlang, Rust, Lua, JavaScript, TypeScript, CSS, HTML, and Bicep is not minimal unless that breadth reflects your real work.

---

# Tools I would explicitly not add

The current stack already covers the relevant use cases:

| Do not add                     | Existing equivalent                                         |
| ------------------------------ | ----------------------------------------------------------- |
| Telescope                      | `fzf-lua`                                                   |
| Neo-tree or nvim-tree          | `oil.nvim`                                                  |
| lualine                        | `mini.statusline`                                           |
| nvim-cmp                       | `blink.cmp`                                                 |
| cmp-nvim-lsp                   | Blink’s native LSP integration                              |
| autopairs.nvim                 | `mini.pairs`                                                |
| Comment.nvim                   | Native Neovim commenting                                    |
| bufferline.nvim                | `fzf.buffers` plus the global statusline                    |
| Trouble.nvim                   | Location list, diagnostics float, and fzf diagnostics       |
| lazygit.nvim                   | `fzf-lua` Git pickers and terminal Git                      |
| noice.nvim / notify.nvim       | Adds substantial UI machinery and visual noise              |
| dashboard/start-screen plugins | Little functional value in a minimal setup                  |
| indent-blankline               | Contradicts the reduced-chrome goal                         |
| Harpoon                        | Oldfiles, buffers, marks, and fzf are enough initially      |
| flash/leap                     | Learn native search and character motions first             |
| todo-comments                  | Search TODO/FIXME with live grep                            |
| folding plugins                | Add only when built-in folding becomes an actual limitation |

The first plausible future addition is a debugger such as `nvim-dap`, but only when interactive debugging becomes a recurring requirement. It should not be installed speculatively.

---

# Recommended final plugin set

A balanced target would be approximately 16 repositories:

### Core

* One colorscheme
* `which-key.nvim`
* `fzf-lua`
* `oil.nvim`
* `gitsigns.nvim`
* `mini.nvim`
* `nvim-treesitter`
* `blink.cmp`
* `friendly-snippets`
* `nvim-lspconfig`
* `mason.nvim`
* `mason-lspconfig.nvim`
* `mason-tool-installer.nvim`
* `conform.nvim`
* `nvim-lint`
* `zen-mode.nvim`

### Add back only when justified

* `persistence.nvim`
* `guess-indent.nvim`
* `nvim-ts-autotag`
* `nvim-treesitter-textobjects`

### Remove

* Second colorscheme
* `LuaSnip`
* Theme persistence and colorscheme picker, unless changing themes is genuinely useful
* Advanced `mini.move`, `mini.splitjoin`, and `mini.bracketed` setup
* Arrow-key disabling
* Mouse disabling
* Redundant HEEx filetype rule
* Dynamic “install every available Treesitter parser when encountered” behavior

---

# Suggested order of changes

1. **Correct behavior without changing the feature set:** fix the source mapping, inlay-hint filter, missing keymap descriptions, location-list comment, HEEx notes, and ELP notes.

2. **Reduce the largest complexity layers:** remove LuaSnip and Treesitter textobjects.

3. **Improve beginner ergonomics:** restore arrows and mouse; make list characters optional; enable wrapping for prose.

4. **Reduce visual and maintenance choices:** keep one colorscheme and improve Zen mode.

5. **Remove speculative features:** sessions, indent guessing, autotagging, unused language servers, and unused formatters should survive only when they solve a real recurring problem.

6. **Keep the configuration in one file for now.** Splitting 777 lines into ten modules would change where the complexity lives, not remove it. The comments are useful; retain them, while deleting stale commentary and unused sections.

After these changes, the configuration would remain powerful but would have a much clearer beginner mental model:

> Find with fzf, browse with Oil, edit with native motions plus mini.ai/surround, understand keys with which-key, navigate code with LSP, format with Conform, inspect changes with Gitsigns, and enter Zen mode when writing.

This was a static review of the supplied file rather than execution under the exact Windows, terminal, Mason, and compiler environment. After editing, validate the result with `:checkhealth` and by opening one representative file for each retained language server.

[1]: https://github.com/neovim/neovim/releases "https://github.com/neovim/neovim/releases"
[2]: https://github.com/neovim/neovim/blob/master/runtime/doc/repeat.txt "neovim/runtime/doc/repeat.txt at master · neovim/neovim · GitHub"
[3]: https://github.com/neovim/neovim/blob/master/runtime/lua/vim/lsp/inlay_hint.lua "https://github.com/neovim/neovim/blob/master/runtime/lua/vim/lsp/inlay_hint.lua"
[4]: https://github.com/nvim-treesitter/nvim-treesitter/issues/8251 "https://github.com/nvim-treesitter/nvim-treesitter/issues/8251"
[5]: https://github.com/nvim-treesitter/nvim-treesitter/wiki/Installation "https://github.com/nvim-treesitter/nvim-treesitter/wiki/Installation"
[6]: https://github.com/neovim/neovim/blob/d9f5940997d8312c2c1612b0457de17b9720d312/runtime/lua/vim/filetype.lua "https://github.com/neovim/neovim/blob/d9f5940997d8312c2c1612b0457de17b9720d312/runtime/lua/vim/filetype.lua"
[7]: https://github.com/windwp/nvim-ts-autotag/blob/main/README.md "https://github.com/windwp/nvim-ts-autotag/blob/main/README.md"
[8]: https://whatsapp.github.io/erlang-language-platform/docs/get-started/editors/neovim/ "https://whatsapp.github.io/erlang-language-platform/docs/get-started/editors/neovim/"
[9]: https://github.com/Saghen/blink.cmp/blob/main/doc/configuration/snippets.md "https://github.com/Saghen/blink.cmp/blob/main/doc/configuration/snippets.md"
[10]: https://neovim.io/doc/user/lsp/ "https://neovim.io/doc/user/lsp/"
[11]: https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim/blob/main/README.md "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim/blob/main/README.md"
