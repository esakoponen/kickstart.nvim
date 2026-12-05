# Keybindings

Leader is `<Space>`. Press `<Space>` and wait to see the menu (which-key), or `<leader>sk` to
search all mappings. `<leader>?` lists only what the current buffer added.

## Start here: eight keys

You do not need the rest of this file to work. These cover most of a session, and everything else
can be found with which-key when you need it.

1. `-` open the directory, `<C-c>` back to the file
2. `<leader>sf` find a file · `<leader><leader>` switch buffer
3. `<leader>sg` grep the project
4. `K` hover · `grd` definition · `grr` references
5. `öd` / `äd` previous / next diagnostic
6. `<leader>f` format the buffer
7. `äh` / `öh` next / previous git hunk · `<leader>gp` preview it · `<leader>gs` stage it
8. `<leader>` and **wait** — the menu shows everything else

## Nordic layout: ö and ä

`[` and `]` need AltGr on a Finnish keyboard, so **`ö` = `[`** and **`ä` = `]`** in normal, visual
and operator-pending mode. Everything below written as `[x`/`]x` is typed `öx`/`äx`. Press `ö` or
`ä` and wait to browse the whole set. As a rule, lowercase steps and **uppercase jumps to the
first/last**.

| Pair | Moves between | From |
|---|---|---|
| `öd` `äd` | diagnostics (`öD` `äD` = first/last) | Neovim |
| `öq` `äq` / `öl` `äl` | quickfix / location list entries | Neovim |
| `öb` `äb` | buffers | Neovim |
| `öa` `äa` / `öt` `ät` | arglist files / tags | Neovim |
| `ö<Space>` `ä<Space>` | add a blank line above / below | Neovim |
| `öh` `äh` | git hunks (`öH` `äH` = first/last) | gitsigns |
| `öc` `äc` | changes, in a diff window (`<leader>gd`) | Neovim |
| `öm` `äm` | function starts (`öM` `äM` = ends) | treesitter |
| `ön` `än` (visual) | select prev/next syntax node (`öN` `äN` = sibling) | Neovim |

Everything under `ö`/`ä` comes from Neovim itself, gitsigns or treesitter — there is no fourth
source to remember.

Macros without AltGr `@`: **`Q`** replays the last recorded macro, whichever register it went
into (`qq` … `q`, then `Q`; `3Q` runs it three times). This is Neovim's own `Q`, not a mapping.

## Files, search, buffers

| Key | Action |
|---|---|
| `-` | open parent directory in oil (editable buffer; `:w` applies renames/deletes) |
| `<leader>sf` / `<leader>s.` | find files / recent files |
| `<leader>sg` / `<leader>sw` | live grep / grep word under cursor |
| `<leader>ss` / `<leader>sS` | symbol names — functions, classes — in this file / in the project |
| `<leader>st` | symbol names from treesitter, no language server needed |
| `<leader><leader>` | switch buffer |
| `<leader>sh` / `<leader>sk` | search help / search keymaps |
| `<leader>sd` / `<leader>sr` | workspace diagnostics / resume last picker |
| `<leader>sp` | list all fzf-lua pickers |
| `<leader>xq` | show / hide the quickfix list — `grr` results, `:make` errors, or `alt-q` from any picker; `äq`/`öq` step through it |
| `<leader>bd` / `<leader>bD` | close buffer keeping layout / discard changes |
| `<leader>w` | write buffer |

Three different questions: `<leader>sf` searches **file names**, `<leader>ss`/`<leader>sS` search
**symbol names**, `<leader>sg` searches **file contents**.

### Managing files in oil

A directory is a buffer of file names. Edit the names as text; `:w` lists the changes, asks for
confirmation, then carries them out. The full guide is [OIL.md](OIL.md).

| Key | Action |
|---|---|
| `-` / `<C-c>` | parent directory, cursor on the current file / close oil, back to the file |
| `<CR>` | open the file or enter the directory |
| `o`, type a name, `:w` | create a file; a name ending in `/` creates a directory |
| `cw` (or any edit), `:w` | rename |
| `dd`, `:w` | delete, **permanently**: this config does not use the trash |
| `dd` … `p`, `:w` | move: cut the line here, paste it in another directory |
| `yy` … `p`, `:w` | copy |
| `u` / `:e!` | undo an edit / discard every change not yet written |
| `<C-p>` | preview the file under the cursor |
| `<C-s>` / `<C-h>` / `<C-t>` | open in a vertical split / horizontal split / new tab |
| `gx` | open with the system's default application |
| `g.` / `_` | hidden files on / off / the working directory |
| `g?` | oil's own list of keys |

## Configuration — `<leader>r`

`r` as in vim**rc**. Everything that edits or maintains this configuration lives here, so the whole
set can be browsed by pressing `<leader>r` and reading the menu.

| Key | Action |
|---|---|
| `<leader>rc` | edit init.lua |
| `<leader>rv` | edit init.lua in a vertical split (opens right) |
| `<leader>rr` | write and re-source the current buffer — apply an edit without restarting |
| `<leader>rd` | open the config directory in oil |
| `<leader>rp` | update plugins (`:packupdate`) |
| `<leader>rm` | Mason — servers, formatters, linters |
| `<leader>rh` | `:checkhealth` |

`rd` exists because `-` opens the parent of the *current file*, which only reaches the config
directory when a config file is already open. `rd` gets there from any project.

The natural loop: `rv` to open it beside your work, edit, `rr` to apply.

## Windows and movement

| Key | Action |
|---|---|
| `<C-h/j/k/l>` | move to the split left/down/up/right |
| `<C-d>` / `<C-u>` | half page down/up, recentred |
| `n` / `N` | next/prev search hit, recentred, folds opened |
| `;` / `,` | repeat the last `äm`-style jump **or** the last `f`/`t`, forward/backward |
| arrow keys | disabled in normal mode (prints a reminder) |
| `<Esc>` | clear search highlight |

Inside an oil buffer `<C-h>` and `<C-l>` belong to oil, not to window movement — use `<C-w>h` and
`<C-w>l` there.

`<C-l>` replaces Neovim's own redraw key, which also ran `:diffupdate`. If a diff looks stale after
an edit, run `:diffupdate` yourself.

### Resizing windows (Neovim's own)

A count sets the size of the step; without one, the step is a single column or row.

| Key | Action |
|---|---|
| `<C-w>>` / `<C-w><` | wider / narrower: `40<C-w>>` adds 40 columns |
| `<C-w>+` / `<C-w>-` | taller / shorter |
| `<C-w>=` | make all splits the same size |
| `{N}<C-w>_` | set the height to N rows; without a count, as tall as possible |
| `{N}<C-w>\|` | set the width to N columns; without a count, as wide as possible (`\|` needs AltGr) |

They work in zen mode too, and the zen window re-centres on the next cursor move: `40<C-w>>` to
see a wide table, `40<C-w><` to return to the 100-column window.

### Between files: links, references and back

These follow what the text points at, with no file picker. All but markdown's `gf` are Neovim's own.

| Key | Action |
|---|---|
| `gf` | open the file named under the cursor. **In markdown**, follow the `[text](target)` link from anywhere in it: the file opens here, at its `#heading` if the link names one, and a web link opens in the browser |
| `gx` | open the URL under the cursor in the browser; a local file opens in the system's default app |
| `grd` / `grr` | go to the definition / list the references, in whatever file they are (LSP) |
| `<C-o>` / `<C-i>` | back / forward through earlier positions, across files: the way back from `gf` and `grd` |
| `<C-^>` | switch to the previous file, and press again to return |

The loop: `gf` or `grd` to follow, read, `<C-o>` to come back. Plain `gf` cannot follow a markdown
link on its own: it needs the cursor on the path, and fails on `FILE.md#heading`.

## Folds

Folds follow the syntax tree, so a fold is a real function or block. Files open unfolded. These are
all Neovim defaults, nothing is remapped.

| Key | Action |
|---|---|
| `za` | toggle the fold under the cursor |
| `zo` / `zc` | open / close it |
| `zR` / `zM` | open every fold / close every fold |
| `zj` / `zk` | move to the next / previous fold |

## Editing

| Key | Action |
|---|---|
| `J` | join lines, cursor stays put |
| `<` / `>` (visual) | shift and keep the selection, so it repeats |
| `<leader>p` (visual) | paste over selection without losing the register |
| `<leader>d` | delete into the black hole register (clipboard untouched) |
| `<leader>cw` | strip trailing whitespace from the buffer (also `:TrimWhitespace`) |
| `gcc` / `gc` (visual) | toggle comment (Neovim built-in) |

Deletes and yanks go to the **system clipboard** (the Windows one, under WSL too). `"0p` pastes the
last *yank*, ignoring deletes.

To replace several words with one you copied: `yiw` on it, then `ciw<C-r>0<Esc>` on the first
target. `<C-r>0` inserts the last yank, and the whole change repeats with `.` on each next word.

A faint vertical line marks where lines should end. It sits just past column 80 (the Unix/Linux
convention), past 72 in commit messages and past 100 in Rust, which set their own limits. Why
those numbers: [LINE-WIDTH.md](LINE-WIDTH.md).

Trailing whitespace is marked with a pastel pink block as you work — never on the line you are
typing, and not at all in insert mode. `<leader>uw` turns that marking off, `<leader>cw` removes
the whitespace itself: **`uw` to stop seeing it, `cw` to clean it.**

## Visual mode

Enter with `v` (character), `V` (whole lines) or `<C-v>` (block). Everything in this table applies
to the selection. Use **`<C-q>`** for block mode in Windows Terminal, which swallows `<C-v>` as
paste before Neovim sees it; `<C-q>` is Vim's documented synonym.

### From this config

| Key | Action |
|---|---|
| `<` / `>` | shift left / right and **keep the selection**, so it repeats |
| `<leader>p` | paste over the selection without losing what you copied |
| `<leader>d` | delete into the black hole register, clipboard untouched |
| `<leader>f` | format just the selected lines |
| `<leader>gs` / `<leader>gr` | stage / discard **exactly the selected lines** (tracked files) |
| `a` / `i` + object | any textobject — `aF`, `ao`, `af`, `a)`, `it` … |
| `sa` + char | surround the selection: select, then `sa)` wraps it in parens |
| `ö` / `ä` | the bracket prefixes work here too, so `ä)` extends to the next unmatched `)` |
| `;` / `,` | repeat the last motion, extending the selection |
| `äm` / `öm` | extend to the next / previous function |

### Neovim's own, worth knowing

| Key | Action |
|---|---|
| `gv` | reselect the previous selection — the undo for a lost selection |
| `o` | jump to the **other end** of the selection, to adjust the side you got wrong |
| `gc` | toggle comment on the selected lines |
| `gra` | code action for the selection |
| `u` / `U` / `g~` | lowercase / uppercase / toggle case |
| `J` | join the selected lines into one |
| `=` | reindent the selection |
| `gq` | reflow to `textwidth` — for comments and prose |
| `r` + char | replace every selected character with that char |
| `:` | starts a command already scoped to the selection (`:'<,'>`) |
| `än` / `ön` | select the next / previous **syntax node** (`äN` / `öN` extend to a sibling) |

### Block mode is the one to learn

`<C-v>` selects a rectangle, and two keys make it powerful:

- `I` inserts at the start of **every** selected line, `A` appends at the end of each.
- `g<C-a>` on a column of zeros turns them into 1, 2, 3 … — renumbering a list in one keystroke.

`<C-v>` then `$` then `A` appends to the end of every line regardless of length, which is how you
add a trailing comma or semicolon to a whole block.

### Two habits worth forming

**Select by structure, not by counting lines.** `vaF` selects the whole function, `vao` the
enclosing `if`/loop, `va)` the parenthesised group. That beats counting `j`s and understands the
language, because it comes from treesitter.

Note that Neovim's own incremental-selection keys `an` and `in` (grow to the parent node, shrink to
the child) are **not available here**: mini.ai claims `an`/`in` for its own "next textobject"
variants, so `an)` means "around the *next* parens" rather than "grow the selection". mini.ai's
structural objects above cover the same ground, and `än`/`äN` remain for node-by-node movement.

**Plain `p` over a selection clobbers your register** — it replaces the selection *and* copies what
it replaced, so you cannot paste the same thing twice. `<leader>p` is the version that does not.

## Textobjects

Use with any operator: `d`, `c`, `y`, `v`. `a` = around (includes delimiters), `i` = inside.

| Object | Selects | From |
|---|---|---|
| `iw` `iW` | word / WORD: a WORD runs to whitespace, so `iW` takes all of `my-word` or `user.name` (`aw` `aW` add the space after) | Neovim |
| `aF` `iF` | whole function definition / its body | treesitter |
| `aC` `iC` | class, module, struct | treesitter |
| `ao` `io` | block: `if`, `case`, `for`, `while` | treesitter |
| `af` `if` | function **call**, e.g. `foo(bar)` | mini.ai |
| `aa` `ia` | argument | mini.ai |
| `at` `it` | HTML/XML tag | mini.ai |
| `a)` `i'` `a"` … | brackets and quotes | mini.ai |
| `ih` | git hunk (`dih` discards a change) | gitsigns |
| `a?` `i?` | prompts for custom delimiters | mini.ai |

Surround: `sa` add (`saiw)` = wrap word in parens), `sd` delete (`sd'`), `sr` replace (`sr'"`),
`sf`/`sF` find, `sh` highlight. After `sa`, an opening bracket adds inner spaces (`saiw{` gives
`{ word }`, `saiw}` gives `{word}`), `t` asks for a tag name (`saiwt` + `div` gives
`<div>word</div>`) and `?` asks for the left and right sides separately.

Plain `s` (substitute one character) is switched off so that `s` always waits for the surround key.
`cl` does the same job.

## LSP

Mostly Neovim built-ins, so they work the same in any modern config.

| Key | Action |
|---|---|
| `K` / `<C-s>` (insert) | hover documentation / signature help |
| `grd` / `gri` / `grr` / `grt` | go to definition / implementation / references / type |
| `grn` / `gra` / `grx` | rename / code action / run codelens |
| `gO` | document symbols into the location list — `<leader>ss` is the picker version |
| `<leader>cr` | references in a picker with preview — the picker version of `grr` |
| `<leader>ci` / `<leader>co` | incoming / outgoing calls — who calls this, what this calls |
| `<leader>e` / `<leader>q` | diagnostic float / diagnostics to location list |
| `<leader>f` | format buffer (also visual) |
| `<leader>ca` / `<leader>cA` | swap this parameter with the next / previous |

The symbol under the cursor gets underlined after a moment, showing its other references.

## Git

`<leader>g` holds two different scopes. Knowing which is which saves confusion:

**Repo-wide pickers** — always available:

| Key | Action |
|---|---|
| `<leader>gg` | changed files (stage/unstage from the picker) |
| `<leader>gl` / `<leader>gL` | log for the repo / for this file |
| `<leader>gB` | branches |

**Actions on the change under the cursor** — only in files git tracks, so they simply will not
appear in an untracked file or a scratch buffer:

| Key | Action |
|---|---|
| `<leader>gs` / `<leader>gr` | stage / discard the hunk (visual: exactly the selection) |
| `<leader>gS` / `<leader>gR` / `<leader>gU` | stage / discard / unstage the whole buffer |
| `<leader>gp` / `<leader>gP` | preview the hunk inline / in a popup |
| `<leader>gb` / `<leader>ga` | blame this line / blame every line, in a split (**a**nnotate) |
| `<leader>gd` / `<leader>gD` | diff this file in a split, against the index / the last commit |
| `<leader>gq` / `<leader>gQ` | hunks of this file / of the whole repo into the quickfix list |
| `<leader>go` | open a commit: message and full diff |
| `<leader>gv` | this file as it was in a revision |
| `<leader>gc` / `<leader>gC` | compare the signs against a revision / against the index again |

`<leader>go`, `<leader>gv` and `<leader>gc` take a revision. A commit hash under the cursor is used
as it is; otherwise they prompt, pre-filled with `HEAD` (`go`) or `HEAD~` (`gv`, `gc`). In the
`<leader>ga` split, `s` shows the line's commit, `r` blames again at it, `Enter` lists its keys.

`<leader>gs` toggles: run it on a staged hunk to unstage. Note `<leader>gd` is git **d**iff, while
`grd` is **g**o to definition — different `d`, different prefix.

**Commit messages** — when git opens Neovim for a message (`git commit`, `git rebase --continue`),
lines wrap at **72 columns** as you type, and `<leader>f` rewraps the whole body to 72. Each
paragraph is joined and refilled, and list items (`- `, `1. `) keep a hanging indent. Left alone:
the subject line, `#` comments, code indented by 4 spaces or a tab, a closing trailer paragraph
(`Signed-off-by: …`), and the diff below `git commit -v`'s scissors line. In visual mode
`<leader>f` wraps only the selection. Lines that must stay apart need a blank line between them,
or a `- ` in front. 72 is git's convention: `git log` indents the body by 4, so it still fits
in 80 columns.

**Inside a diff** — `<leader>gd` opens a 2-way diff: the staged version (index) on the left, your
working file on the right. These are Neovim's own diff-mode keys:

| Key | Action |
|---|---|
| `äc` / `öc` | next / previous change |
| `do` / `dp` | take the other side's version of this change / push yours to the other side |
| `:diffupdate` | recompute the diff after edits |
| `:q` | close the diff window |

**Merge conflicts** — run `git mergetool` in the shell. Each conflicted file opens in Neovim as
three panes: **LOCAL** (ours) | **MERGED** (the result, which you edit) | **REMOTE** (theirs).
In a **rebase** the roles swap: LOCAL is the branch you are rebasing onto, REMOTE is your commit.

| Key | Action |
|---|---|
| `<C-h>` / `<C-l>` | move between panes |
| `äc` / `öc` | next / previous conflict |
| `:diffget LOCAL` / `:diffget REMOTE` | in the middle pane: take that side's version of this conflict |
| `:diffupdate` | refresh the highlighting after editing by hand |
| `:wqa` | save the result; git marks the file resolved (`git add`) and opens the next one |
| `:cq` | give up on this file: git puts back the conflicted version, **dropping your edits to it**, leaves it unresolved and asks whether to go on to the next file |
| `<leader>gb` | in LOCAL or REMOTE: the commit behind the line under the cursor — hash, author, committer, both dates, full message. Press it again to step into the popup and scroll |

Every line that differs in the LOCAL and REMOTE panes ends with the 8-character hash and author of
the commit that last changed it. During a rebase, REMOTE shows your commit's hash from before
the rebase.

To keep both sides, delete the three marker lines (`<<<<<<<`, `=======`, `>>>>>>>`) instead of
using `:diffget`. To take only some lines, yank them in a side pane and paste them into the middle.

Finishing a rebase without leaving Neovim: `:!git status`, `:!git add %` for the current file, then
`:!git -c core.editor=true rebase --continue`. That keeps the commit message as it was. To edit the
message, run `git rebase --continue` in the `<leader>t` terminal instead. A plain `:!git rebase
--continue` would try to open the editor where it has no terminal. If anything is left unstaged,
git refuses to continue: `git stash --keep-index` puts it aside without touching what is staged.

A Neovim started this way does not save a session, so `<leader>Ss` still restores your real one.
The tool is set in git, not in this repo — once per machine (Windows and WSL each have their own):

    git config --global merge.tool nvimdiff2
    git config --global mergetool.keepBackup false   # no .orig files left behind
    git config --global mergetool.prompt false       # no "Hit return" before each file

## Debugging — F-keys and `<leader>D`

Python, C/C++/Rust, C# and Elixir debug out of the box; Mason installs their adapters. A project's
`.vscode/launch.json` is read too. JS/TS, Ruby and Erlang have no debugger configured.

| Key | Action |
|---|---|
| `<F5>` / `<leader>Dc` | start a session (pick a configuration), or continue to the next breakpoint |
| `<F9>` / `<leader>Db` | toggle a breakpoint on this line |
| `<leader>DB` | conditional breakpoint — prompts for the condition |
| `<F10>` / `<leader>Dn` | step over (next line) |
| `<F11>` / `<leader>Di` | step into |
| `<F12>` / `<leader>Do` | step out |
| `<leader>Dl` | run the last configuration again |
| `<leader>Dt` | terminate the session |
| `<leader>Dr` | REPL: evaluate expressions in the paused program |
| `<leader>Dv` | show / hide the debug panel |

The **debug panel** opens by itself when a session starts and closes when it ends. Its tabs
(variables, watches, call stack, breakpoints, REPL) are picked with the letter shown in its title
bar; `g?` inside it lists its keys. While paused, each variable's value is shown inline in the code.

Windows Terminal uses F11 for fullscreen, so `<F11>` never reaches Neovim there: use `<leader>Di`,
or unbind F11 in Windows Terminal's settings. On a laptop where F-keys need Fn, the `<leader>D`
column has every step.

Python launches the current file. C/C++/Rust and C# ask for the program to run (the executable,
or the `.dll`), so build it first. Elixir runs `mix test` under the debugger.

## Tests — `<leader>T`

vim-test runs each language's own test command (pytest, `cargo test`, `mix test`, rspec/minitest,
`dotnet test`, jest/vitest, rebar3 eunit/ct, ctest, busted) in one terminal split at the bottom.
The split is reused for every run and stays open, so the output is there to read; `:q` closes it,
and the next run brings it back.

| Key | Action |
|---|---|
| `<leader>Tn` | the test nearest the cursor |
| `<leader>Tf` | every test in this file |
| `<leader>Ta` | the whole suite |
| `<leader>Tl` | the last run again — works from any file, not only the test |
| `<leader>Tv` | jump back to the test file that last ran |

The loop: `Tn` in the test, jump into the code to fix it, `Tl` from there, `Tv` to go back.

## Completion (insert mode)

| Key | Action |
|---|---|
| `<C-y>` | accept the selected item |
| `<C-n>` / `<C-p>` | next / previous item |
| `<C-space>` | show menu, then toggle documentation |
| `<C-k>` / `<C-s>` | signature help (blink's key / Neovim's own) |
| `<Tab>` / `<S-Tab>` | jump between placeholders of an expanded snippet |
| `<C-b>` / `<C-f>` | scroll the documentation window |
| `<C-e>` | cancel |

The documentation window does not open by itself — `<C-space>` shows it when wanted. Snippets come
from friendly-snippets through Neovim's own `vim.snippet`; there is no separate snippet engine.
`<Tab>` also completes in `:` and `/`.

## Terminal, toggles and sessions

| Key | Action |
|---|---|
| `<leader>t` | terminal in a split along the bottom, toggles; keeps running when hidden. PowerShell 7 on Windows, bash on Linux/WSL |
| `<Esc><Esc>` (terminal) | leave terminal mode — then `<leader>t` hides the window |
| `<leader>up` / `<leader>uP` | markdown preview in the browser: start / stop |
| `<leader>uc` | change colorscheme (live preview, remembered across restarts) |
| `<leader>uz` | zen mode |
| `<leader>uw` | trailing-whitespace marking, the pink blocks (**on** by default) |
| `<leader>ul` | all invisible characters — tabs, trailing dots, nbsp (off by default, this window) |
| `<leader>uf` | format on save (off by default, session only) |
| `<leader>uh` | inlay hints (this buffer only) |
| `<leader>ub` | inline git blame on the cursor line, after a second's pause |
| `<leader>uW` / `<leader>uL` / `<leader>uN` | git: word diff / changed-line backgrounds / changed-line numbers |
| `<leader>uG` / `<leader>uD` | git: signs on and off / removed lines shown in place |
| `<leader>uu` | undo tree: every earlier state, including undone branches; moving the cursor in it restores that state |
| `<leader>Ss` / `<leader>Sl` / `<leader>Sf` | restore session: this directory / last / pick |
| `<leader>Sd` | do not save the session on exit |

`<C-j>` / `<C-k>` move between the code and the terminal. Moving into the terminal lands in
normal mode, for scrolling and yanking its output; press `i` to type in the shell, and `<Esc><Esc>`
before moving out again.

The git toggles apply to every file git tracks, not only the current one, and exist only in such
files. `<leader>uD` uses a gitsigns option marked deprecated upstream; it still works.

`uw` and `ul` overlap but are not the same: **`uw`** marks only trailing whitespace, in pink, and is
on; **`ul`** reveals every invisible character including tabs and non-breaking spaces, and is off.

`<leader>up` serves the current file and reloads it as you type. Mermaid diagrams and KaTeX maths
render, and both ship inside the plugin, so neither needs a network connection. Why a browser, and
the alternatives that were compared: [MARKDOWN-PREVIEW.md](MARKDOWN-PREVIEW.md).

Sessions are **saved automatically on quit**, per directory and git branch; restoring is manual.

## Why the keys are where they are

**Most of what you press is Neovim's own.** `grr grn gra gri grt grx gO K`, the whole `ö`/`ä`
bracket family, every `z*` fold key, `gcc`. That knowledge transfers to any config, any tutorial and
`:help` — it is not specific to this setup. `grd` is the one `gr` key this config adds, because
Neovim leaves go-to-definition unmapped.

**The prefixes are namespaces**, not arbitrary letters:

| Prefix | Means |
|---|---|
| `<leader>s` | **s**earch for something |
| `<leader>g` | **g**it |
| `<leader>u` | **u**I toggle |
| `<leader>b` | **b**uffer |
| `<leader>c` | **c**ode |
| `<leader>r` | **r**c / config |
| `<leader>S` | **S**ession |
| `<leader>x` | lists — quickfix, and later diagnostics lists |
| `<leader>D` | **D**ebug |
| `<leader>T` | **T**est |

**Known rough edges, kept on purpose.** These are real, and changing them would cost more than it
saves once the keys are learned:

- `<leader>s` and `<leader>S` differ only by Shift — Search versus Session.
- Shift carries meaning in several pairs: `bd`/`bD`, `gl`/`gL`, `gs`/`gS`, `ss`/`sS`, `ca`/`cA`.
  This follows LazyVim's convention, so it is at least a common one.
- `<leader>e` and `<leader>q` are inherited from kickstart; the letters describe the action less
  well than the rest, and `q` produces a **loc**ation list rather than a quickfix list.

## Reserved for future use

Decided in advance so that adding a plugin later never forces a key you already know to move.

| Reserved | For |
|---|---|
| `<leader>r` | **configuration only** — see the section above; the letters are already fixed |
| `<leader>x` | lists: `xq` is taken by the quickfix toggle; the rest is kept for diagnostics lists, e.g. trouble.nvim (`<leader>xx`) |
| `<leader>a` | AI / agent tooling |
| `<leader>n` | notes or notifications |
| `<leader>m` | marks, or make / build |

Still free beyond those: `<leader>` + `h i j k o v y z` and most capitals.

Features removed earlier left their keys free, so re-adding them needs no remapping: `<A-hjkl>`
(mini.move), `gS` (mini.splitjoin), and the unused `öX`/`äX` letters (mini.bracketed).

**The rule when a convention collides with an existing key: add, do not move.** If a new plugin
wants `<leader>xx` and something similar already lives on `<leader>q`, bind the new key as well and
keep both. One extra line, and nothing already learned breaks.
