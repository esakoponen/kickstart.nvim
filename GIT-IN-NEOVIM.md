# Git in Neovim: blame for every line, and one commit's changes

Git tools and plugins for Neovim, weighed against two requirements. For each tool: what it is, how
it covers each requirement, and whether it fits this configuration.

**Status:** analysis; no plugin was installed. Every gitsigns feature now has a key (see "Keys").
Researched on 2026-11-30 from each project's README, `doc/*.txt` and source. gitsigns is described
as of commit `1e9d0fb` (2026-10-29), the version on Linux, and was tested headless there against
this repository; mini.diff was tested on Windows. Colours are each plugin's defaults; whether to
change them waits until the tools have been tried as they are.

All machines run the newest version of every plugin. A machine with an older gitsigns behaves
differently (before October 2026 `show_commit()` existed, `show(<rev>)` opened the file rather than
the commit, and the diff panel and unified views did not exist), so run `:packupdate` there.

## What is installed

| Tool             | State                              | Used for                                                                                                                             |
| ---------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| gitsigns.nvim    | installed, enabled                 | every feature on a key: signs, hunks, blame (`<leader>gb`, `ga`, `ub`), diffs, quickfix, revisions; see "Keys"                       |
| fzf-lua          | installed, enabled                 | git pickers: `<leader>gg` status, `<leader>gl` / `<leader>gL` log (repo / file), `<leader>gB` branches; `:FzfLua git_blame` (no key) |
| mini.nvim        | installed, git modules not enabled | holds mini.diff and mini.git; `init.lua` sets up only its ai, surround, statusline and pairs modules                                 |
| Merge-view blame | own code in `init.lua`             | not a plugin: hash and author on conflicting lines in `git mergetool`'s LOCAL and REMOTE panes                                       |
| lazygit          | on the system                      | terminal program (Chocolatey and WinGet on Windows; also in WSL); no wrapper or key in `init.lua`                                    |
| tig              | on the system                      | terminal program (comes with Git for Windows; also in WSL); no wrapper or key in `init.lua`                                          |

Everything else below is **not installed**: blame.nvim, diffview-plus.nvim, vim-fugitive,
agitator.nvim, git.nvim, git-blame.nvim, gitlineage.nvim, neogit, lazygit.nvim and snacks.nvim.

## Keys

`ä` and `ö` stand for `]` and `[` on the Finnish keyboard, so `äh` is `]h`. Plugin defaults that
use `~`, `[`, `]` or `\` need AltGr unless they are bracket pairs, which `ä`/`ö` reach.

### Mapped in this configuration

| Key                         | Where                                    | Action                                                              | From                                  |
| --------------------------- | ---------------------------------------- | ------------------------------------------------------------------- | ------------------------------------- |
| `<leader>gg`                | anywhere                                 | changed files (git status) picker                                   | fzf-lua `git_status`                  |
| `<leader>gl` / `<leader>gL` | anywhere                                 | log picker for the repo / for this file                             | fzf-lua `git_commits`                 |
| `<leader>gB`                | anywhere                                 | branches picker                                                     | fzf-lua `git_branches`                |
| `äh` / `öh`                 | files git tracks                         | next / previous hunk                                                | gitsigns `nav_hunk`                   |
| `äH` / `öH`                 | files git tracks                         | last / first hunk                                                   | gitsigns `nav_hunk`                   |
| `<leader>gs` / `<leader>gr` | files git tracks (visual: the selection) | stage / reset the hunk; `<leader>gs` on a staged hunk unstages it   | gitsigns                              |
| `<leader>gS` / `<leader>gR` | files git tracks                         | stage / reset the whole buffer                                      | gitsigns                              |
| `<leader>gU`                | files git tracks                         | unstage the whole buffer                                            | gitsigns `reset_buffer_index`         |
| `<leader>gp` / `<leader>gP` | files git tracks                         | preview the hunk inline / in a popup                                | gitsigns                              |
| `<leader>gb`                | files git tracks                         | blame this line: the full commit in a float                         | gitsigns `blame_line`                 |
| `<leader>ga`                | files git tracks                         | blame every line, in a split (annotate)                             | gitsigns `blame`                      |
| `<leader>gd` / `<leader>gD` | files git tracks                         | diff this file against the index / the last commit, in a split      | gitsigns `diffthis`                   |
| `<leader>gq` / `<leader>gQ` | files git tracks                         | hunks of this file / of the whole repo into the quickfix list       | gitsigns `setqflist`                  |
| `<leader>go`                | files git tracks                         | open a commit: message and full diff                                | gitsigns `show(<rev>)`                |
| `<leader>gv`                | files git tracks                         | this file as it was in a revision                                   | gitsigns `show(<rev>:%)`              |
| `<leader>gc` / `<leader>gC` | files git tracks                         | compare the signs against a revision / against the index again      | gitsigns `change_base` / `reset_base` |
| `<leader>ub`                | files git tracks                         | toggle inline blame on the cursor line                              | gitsigns                              |
| `<leader>uW` / `<leader>uL` | files git tracks                         | toggle word diff / changed-line backgrounds                         | gitsigns                              |
| `<leader>uN` / `<leader>uG` | files git tracks                         | toggle changed-line numbers / git signs                             | gitsigns                              |
| `<leader>uD`                | files git tracks                         | toggle removed lines shown in place (deprecated upstream)           | gitsigns `toggle_deleted`             |
| `ih`                        | files git tracks (operator, visual)      | the hunk as a textobject: `dih`, `vih`                              | gitsigns `select_hunk`                |
| `<leader>gb`                | `git mergetool`'s LOCAL / REMOTE panes   | the commit behind the line: hash, author, committer, dates, message | own code in `init.lua`                |
| `äc` / `öc`                 | diff mode, merge panes                   | next / previous change or conflict                                  | Neovim                                |
| `do` / `dp`                 | diff mode                                | take the other side's change / push yours to the other side         | Neovim                                |
| `<leader>f`                 | a commit message                         | rewrap the body at 72 columns                                       | own code in `init.lua`                |

`<leader>go`, `<leader>gv` and `<leader>gc` use a commit hash under the cursor as it is, and
otherwise prompt for a revision, pre-filled with `HEAD` (`go`) or `HEAD~` (`gv`, `gc`). The `<leader>u`
git toggles are global: they apply to every buffer gitsigns has attached.

[KEYBINDINGS.md](KEYBINDINGS.md), "Git", has the full list with merge-conflict commands.

### Default keys inside the installed plugins' views

These need no mapping: the plugin sets them in its own picker or window.

| Key                            | Where                                | Action                                                                      |
| ------------------------------ | ------------------------------------ | --------------------------------------------------------------------------- |
| `Enter`                        | fzf-lua status picker (`<leader>gg`) | open the file                                                               |
| `left` / `right`               | fzf-lua status picker                | stage / unstage the file                                                    |
| `ctrl-x`                       | fzf-lua status picker                | reset the file (discards its changes)                                       |
| `Enter`                        | fzf-lua repo log (`<leader>gl`)      | check out the commit (detached HEAD)                                        |
| `ctrl-d`                       | fzf-lua repo log                     | list the commit's changed files, each with its diff in the preview          |
| `Enter`                        | fzf-lua file log (`<leader>gL`)      | open the file as it was in that commit                                      |
| `ctrl-s` / `ctrl-v` / `ctrl-t` | fzf-lua file log and blame           | the same in a split / vertical split / tab                                  |
| `ctrl-y`                       | fzf-lua repo log, file log and blame | copy the commit hash                                                        |
| `Enter`                        | fzf-lua blame (`:FzfLua git_blame`)  | jump to the line                                                            |
| `Enter`                        | fzf-lua branches (`<leader>gB`)      | switch to the branch                                                        |
| `ctrl-a` / `ctrl-x`            | fzf-lua branches                     | create a branch named by the query / delete the branch                      |
| `Tab`, `alt-a`, then `alt-q`   | any fzf-lua file list                | select entries / all of them, then send them to the quickfix list           |
| `s` / `S` / `e`                | `:Gitsigns blame` panel              | show the line's commit in a vertical split / a new tab / the current window |
| `r` / `R`                      | `:Gitsigns blame` panel              | blame again at the line's commit / at its parent                            |
| `d`                            | `:Gitsigns blame` panel              | diff the file at the line's commit, in a tab                                |
| `D`                            | `:Gitsigns blame` panel              | open the line's whole commit in the diff panel (below)                      |
| `g?`                           | `:Gitsigns diff` panel               | list the panel's keys                                                       |
| `Enter`                        | `:Gitsigns diff` panel               | open the file, or fold a directory; on the commit line, show its message    |
| `äf` / `öf`                    | `:Gitsigns diff` panel or its file   | next / previous file, keeping focus where it is                             |
| `gu`                           | `:Gitsigns diff` panel               | switch between split and unified (removed lines inline) layouts             |
| `s` / `u` / `Space`            | `:Gitsigns diff` panel               | stage / unstage / toggle the file (working-tree comparisons)                |
| `q`                            | `:Gitsigns diff` commit message      | close the message                                                           |
| `Enter`                        | `:Gitsigns blame` panel              | menu of the keys above; hold `Alt` to use them while the menu is open       |

gitsigns also has `Enter`, `<C-o>` and `<C-i>` for moving through commits in the commit buffer that
`show(<rev>)` opens. They sit behind its experimental `_commit_maps` option, which is off by default
and not set here.

### Default keys if mini.diff were enabled

| Key                      | Action                              | Clash                                                      |
| ------------------------ | ----------------------------------- | ---------------------------------------------------------- |
| `gh` / `gH`              | apply / reset the hunks in a region | `gh` is Neovim's "start Select mode", rarely used          |
| `gh` (operator)          | the hunk as a textobject            | gitsigns' `ih` does the same                               |
| `äh` / `öh`, `äH` / `öH` | next / previous, last / first hunk  | the same keys as gitsigns; gitsigns' buffer-local maps win |

Enabling mini.diff for the one-commit buffer only (see "B with mini.diff") avoids the clash.
mini.git sets no keys; its docs suggest mapping `show_at_cursor` yourself.

### Default keys of the plugins not installed

| Plugin          | Where                | Keys                                                                                                                                         |
| --------------- | -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| blame.nvim      | blame window         | `<TAB>` / `<BS>` blame at the line's commit / back, `i` commit info, `<CR>` show the commit, `y` copy the hash, `o` open in browser          |
| vim-fugitive    | `:Git blame` split   | `<CR>` open the commit, `o` / `O` / `p` in a split / tab / preview, `-` reblame at the commit, `P` / `~` at a parent, `A` / `C` / `D` resize |
| gitlineage.nvim | history split        | `äc` / `öc` next / previous commit, `yc` copy the hash, `<CR>` open the commit in diffview                                                   |
| diffview-plus   | its tab              | `g?` lists the keys                                                                                                                          |
| neogit          | its buffers          | `?` lists the keys                                                                                                                           |
| lazygit, tig    | the terminal program | `?` (lazygit) or `h` (tig) lists the keys                                                                                                    |

agitator.nvim, git-blame.nvim and the git.nvim plugins expose commands or functions and leave the keys
to you. fugitive's `~` needs AltGr.

## Requirements

**A. Blame for every line, toggled per buffer.** One key shows, for every line of the open file,
who last changed it. The point is to see at a glance whether a line is mine or somebody else's, and
who wrote each one. The ideal layout keeps the relative line numbers and adds a column next to them
with the commit's 8-character hash.

**B. One commit's changes, highlighted in the file.** Given a commit hash, one toggle shows how that
commit changed the file. Added and changed lines are green, removed lines red. `+`, `-` and `~`
appear in the sign or status column.

### Author or committer?

Every commit records two people. The _author_ wrote the change. The _committer_ last applied it,
for example by rebasing, cherry-picking or merging a patch from someone else. They are usually the
same person. Blame ranks lines by author, and every tool below shows the author by default. "Who
changed this line?" is therefore the author. The committer differs only after history has been
rewritten or patches applied. Of the tools below, only tig, blame.nvim and git-blame.nvim can show
the committer as well.

## Verdict

| Tool               | Installed     | Kind              | A: blame for every line                       | B: one commit in the file               | Verdict                          |
| ------------------ | ------------- | ----------------- | --------------------------------------------- | --------------------------------------- | -------------------------------- |
| gitsigns.nvim      | enabled       | Lua plugin        | `:Gitsigns blame` split; "You" on cursor line | yes, tested: file at `<sha>`, or panel  | use first: both, no new plugin   |
| mini.diff          | not enabled   | mini.nvim module  | —                                             | yes, tested: ref text `<sha>~`, overlay | fallback for B; beside gitsigns  |
| blame.nvim         | no            | Lua plugin        | every line, right edge; can mark yours        | —                                       | try for A if split not enough    |
| diffview-plus.nvim | no            | Lua plugin        | —                                             | own tab: `diff1_inline`, `<sha>^!`      | gitsigns' diff panel covers it   |
| vim-fugitive       | no            | Vim script plugin | `:Git blame` split                            | two-window diff only                    | full git UI; overlaps gitsigns   |
| agitator.nvim      | no            | Lua plugin        | sidebar: date and author, no email            | — (time machine marks no lines)         | not needed                       |
| git.nvim           | no            | Lua plugin        | `:GitBlame` split                             | two-window diff                         | not needed; Windows caveat       |
| git-blame.nvim     | no            | Lua plugin        | cursor line only                              | —                                       | not needed: `<leader>ub` does it |
| gitlineage.nvim    | no            | Lua plugin        | — (line history, `git log -L`)                | —                                       | not needed                       |
| neogit             | no            | Lua plugin        | — (no blame view, issue #1445)                | via diffview only                       | not needed                       |
| mini.git           | not enabled   | mini.nvim module  | `:vert Git blame -- %`, raw split             | —                                       | not needed                       |
| lazygit            | on the system | terminal UI       | — (no blame action)                           | own panes only                          | not for A or B                   |
| tig                | on the system | terminal UI       | `tig blame`, author + committer               | `tig show <sha>`, outside Neovim        | not for A or B                   |

"—" means the tool does not do it. blame.nvim is FabijanZulj's, git.nvim dinhhuy258's,
git-blame.nvim f-person's; diffview-plus.nvim is a maintained fork of diffview.nvim. The lazygit
wrappers (lazygit.nvim, snacks.nvim) are not installed. Each tool's section below has the details.

**No tool puts blame in the number or status column**, which is the ideal layout for A. A search
of GitHub and the web found none. statuscol.nvim accepts custom segments but ships
no blame segment. That layout would have to be written: about 25 lines in `init.lua`, sketched
under [A in a column of its own](#a-in-a-column-of-its-own).

## What the installed plugins already do

### A with gitsigns

| How                   | Shows                                                                                         | Keys                                                                        |
| --------------------- | --------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| `<leader>ga`          | split to the left, scroll-bound: hash, author, date per line, coloured per commit, age stripe | `s` shows the commit, `S` in a tab, `r` reblames at it; `Enter` lists these |
| `<leader>ub` (mapped) | author, relative date and summary at the end of the cursor line only; your lines say "You"    | toggle on and off                                                           |
| `<leader>gb` (mapped) | the full commit behind the cursor line, in a float                                            | —                                                                           |

"You" means the author matches `git config user.name`.

The split answers "who wrote each line": scroll and read. "Mine or not" takes reading names, since
the split does not mark your own lines. `<leader>ub` does mark them, but one line at a time.

### B with gitsigns, in the file (tested)

```vim
:Gitsigns show aae7c6d:%                  " opens the file as it was in aae7c6d
:Gitsigns change_base aae7c6d~            " in that buffer: compare with the commit's parent
:lua require('gitsigns').diffthis(nil, { unified = true })   " removed lines inline; repeat to close
```

With the keys: `<leader>gv` on the hash, then `<leader>gc` with `<sha>~`. The `diffthis` step has
no key yet.

In that buffer the sign column marks exactly the commit's changes, with the `+ ~ _ ‾` signs
configured in `init.lua`. `diffthis` with `unified = true` adds the commit's removed lines as
virtual lines in place, in that window only, until it is run again. `äh` / `öh` step between the
changes.

Tested on Linux with `aae7c6d` ("pyright uses the project's .venv"), which changes 1 line of
`init.lua` and adds 9: gitsigns reported one changed hunk and one added hunk of 9 lines, and the
unified view drew the removed line in place. `80f56f4`, which only adds 3 lines, gave a single
added hunk of 3. `change_base <sha>~` on the **working file** instead also marks every later
change, so the base must be set in the file as it was at the commit.

Default highlights:

| What                             | Shown by                                    | Default highlight                                                               |
| -------------------------------- | ------------------------------------------- | ------------------------------------------------------------------------------- |
| removed lines, in place          | `diffthis(nil, { unified = true })`         | `GitSignsDeleteVirtLn`                                                          |
| backgrounds on added and changed | `:Gitsigns toggle_linehl` (`<leader>uL`)    | `GitSignsAddLn` / `GitSignsChangeLn`, linked to the colourscheme's diff colours |
| changed words in changed lines   | `:Gitsigns toggle_word_diff` (`<leader>uW`) | gitsigns' own                                                                   |

The unified `diffthis` replaces `toggle_deleted` (`<leader>uD`) for this job. `toggle_deleted` is
still marked deprecated, and like `toggle_linehl` and `toggle_word_diff` it is **global**: it
applies to every buffer gitsigns has attached. The unified view is per window and not deprecated.
One key doing all three steps would be about 10 lines in `init.lua`.

### B with gitsigns, as a panel (tested)

```vim
:Gitsigns diff --commit aae7c6d --diff=unified
```

The diff panel, new in gitsigns in autumn 2026, opens a tab with the commit's files in a tree on the
left and the selected file on the right. The commit's hash and summary sit above the tree; `Enter`
on them shows the full message. `--diff=unified` (or `gu` in the panel) shows each file in one
window with removed lines inline; the default is a two-window split. `äf` / `öf` step from file to
file. `D` in the `<leader>ga` blame split opens the line's commit here.

Tested on Linux with `aae7c6d`: the panel opened with the file tree, and the first file showed its
removed lines inline. This covers the whole commit, every file, where the recipe above covers one
file in your own window. It has no key yet.

### B with mini.diff (tested)

mini.diff is part of mini.nvim, which is installed, but not enabled. Since gitsigns gained its
unified view, mini.diff is not needed for B; it stays here as the tested alternative. It can compare
any buffer with any reference text:

1. Load `git show <sha>:<path>` into a scratch buffer.
2. Give that buffer `vim.b.minidiff_config = { source = MiniDiff.gen_source.none() }`.
3. Set the reference: `MiniDiff.set_ref_text(0, <output of git show <sha>~:<path>>)`.
4. `MiniDiff.toggle_overlay(0)`.

Tested on the same commit: one added hunk of 3 lines. The overlay colours added lines
(`MiniDiffOverAdd`) and shows removed lines as virtual lines (`MiniDiffOverDelete`). Changed lines
of equal length get a word diff beside the old line. Signs are configurable, for example
`{ add = '+', change = '~', delete = '-' }`. Like gitsigns' unified view, the overlay is per buffer. The catch is that mini.diff would run beside gitsigns, which already owns change
signs. That is two plugins drawing signs, so it should be limited to the commit buffer.

## The other tools

### blame.nvim (FabijanZulj)

https://github.com/FabijanZulj/blame.nvim · Lua, no dependencies, last commit 2026-02-12.

`:BlameToggle [window|virtual]` toggles blame for the current buffer.

- **`window`**: a scroll-bound split to the left. Lines from the same commit share a colour.
- **`virtual`**: blame text on **every line of the buffer**, right-aligned at the window's edge. With
  `virtual_style = "float"` it sits closer to the code. This is the only tool that shows blame for
  the whole file inside the file's own window.
- **Format**: the default shows hash, date and author. A `format_fn` receives the full porcelain
  record, including `author_email` and `committer`. Comparing `author_email` with your
  `git config user.email` and choosing a highlight would mark your own lines, but you would have to
  write that function.
- Also: `<TAB>` / `<BS>` blame again at the line's commit and back, `i` commit info, `<CR>` show the
  commit, `y` copy the hash.

The closest fit for A. The right edge is not the number column, but it needs no split.

### diffview-plus.nvim

https://github.com/dlyongemallo/diffview-plus.nvim · Lua, Neovim 0.10+, last commit 2026-11-29. A
maintained fork of sindrets/diffview.nvim, which has had no commit since June 2024.

- `:DiffviewOpen <sha>^!` shows exactly one commit: a file panel beside its diffs.
  `:DiffviewFileHistory %` lists the current file's commits, each diffed against its parent.
- The fork's **`diff1_inline`** layout shows each file in one window. Removed lines are virtual
  lines, and added and changed lines get `DiffAdd` / `DiffChange` backgrounds with word-level
  highlights. That matches B's colours.
- It opens in its own tab, not in your buffer. The inline view's source sets no sign text, so the
  `+ - ~` marks are probably missing (not confirmed).

gitsigns' own diff panel (`:Gitsigns diff --commit <sha> --diff=unified`) now does the same job
with the installed plugin: a file tree, one commit, removed lines inline. diffview-plus still offers
more, such as file history, but there is no longer a gap that needs it.

### vim-fugitive

https://github.com/tpope/vim-fugitive · Vim script, no dependencies, last commit 2026-03-07.

- `:Git blame [flags]` opens a scroll-bound split with git blame's own columns: hash, author and
  date. Flags such as `-w -C -M` pass through. `A` / `C` / `D` resize the split to the end of the
  author, commit or date column. `<CR>` opens the commit, and `-` blames again at that commit.
- One commit as a diff takes two windows: open the file at the commit with `:Gedit <sha>:%`, then
  run `:Gdiffsplit <sha>~`.

The most complete git interface for Vim, but it overlaps gitsigns for A and only offers a two-window
diff for B.

### agitator.nvim

https://github.com/emmanueltouzery/agitator.nvim · Lua, last commit 2026-07-09.

- `git_blame_toggle()` opens a blame sidebar showing date and author, coloured per commit. Its
  formatter receives only the author's name, summary and date, with no email, so it cannot tell your
  lines from others' reliably.
- `git_time_machine()` steps through past versions of the file in a read-only window, but marks no
  changed lines.

### git.nvim

Two plugins share the name:

- **dinhhuy258/git.nvim** (https://github.com/dinhhuy258/git.nvim, last commit 2026-03-08) is a
  small fugitive clone in Lua. `:GitBlame` opens a split with git blame's raw output, colouring
  hashes per commit, and `<CR>` opens the commit. `:GitDiff [rev]` is a two-window diff. The README
  warns that "some features may not work on window".
- **wsdjeg/git.nvim** (https://github.com/wsdjeg/git.nvim) needs job.nvim. `:Git blame` opens a
  tab with blame on the left.

Neither does more than gitsigns already does.

### git-blame.nvim (f-person)

https://github.com/f-person/git-blame.nvim · Lua, last commit 2025-11-05.

Blame for the cursor line only, as virtual text. Its template can show `<committer>` as well as
`<author>`. Otherwise it repeats `<leader>ub`.

### gitlineage.nvim

https://github.com/LionyxML/gitlineage.nvim · Lua, last commit 2026-02-14.

Runs `git log -L` on the cursor line or a selection, and lists that range's history in a split.
`]c` / `[c` step through the commits, and `<CR>` opens one in diffview. It answers "how did these
lines evolve?", not A or B. mini.git's `show_at_cursor()` gives the same history without a new
plugin.

### neogit

https://github.com/NeogitOrg/neogit · Lua, last commit 2026-11-30.

A Magit-style git interface. It has no blame view: issue #1445 asks for one and points users to
gitsigns, blame.nvim and fugitive. Commit diffs go through diffview.

### mini.git

Part of mini.nvim (installed, not enabled). `:vert Git blame -- %` puts git blame's raw output in a
split, and the docs give an autocmd that aligns and scroll-binds it. It adds nothing that
`:Gitsigns blame` lacks.

### lazygit, lazygit.nvim and snacks.nvim

- **lazygit** (https://github.com/jesseduffield/lazygit, Go) is a terminal UI for git, with
  Windows builds. Its key list has no blame action, and commit diffs stay in its own panes.
- **lazygit.nvim** (https://github.com/kdheepak/lazygit.nvim) and **snacks.nvim**'s `lazygit` open
  it in a floating terminal. `Snacks.git.blame_line()` shows the cursor line's history in a float.

Useful for staging, rebasing and browsing, as covered in
[FEATURE-COMMIT-VIEW.md](FEATURE-COMMIT-VIEW.md). They do not help with A or B.

### tig

https://github.com/jonas/tig · C, ncurses, last commit 2026-11-11.

- `tig blame <file>` shows a full-screen blame with configurable columns, **author and committer
  both available**. `,` blames again at the parent commit.
- `tig show <sha>` shows one commit's patch.

Both run outside Neovim. On Windows, tig comes with Git for Windows.

## A in a column of its own

Nothing ready-made gives the layout described in A. It would be written as a window-local
`'statuscolumn'`: signs, then the line numbers as now, then an 8-character hash.

```
+  3 a1b2c3d4  local function foo()
   2 a1b2c3d4    return bar
  12 9f8e7d6c  end
   1 ________    -- not yet committed
```

- **Data:** `git blame --porcelain --contents -` with the buffer's text, run asynchronously. Using
  `--contents -` keeps unsaved edits from shifting hashes onto the wrong lines. The result is stored
  per buffer, one hash per line, and refreshed on save.
- **Mine or not:** the porcelain output includes `author-mail`. Hashes of lines whose author matches
  `git config user.email` could use a different, existing highlight group, such as `Comment` for
  your own lines and `Normal` for others'. That answers "mine or somebody else's" at a glance
  without reading names.
- **Who:** `<leader>gb` on a line already shows the full commit, including author and committer.
- **Off:** restores the normal `'statuscolumn'`.
- **Cost:** 9 columns of width while on, and about 25 lines in `init.lua`.

## Recommendation

1. **B:** use gitsigns, which is installed and tested. In the file: `<leader>gv` on the hash,
   `<leader>gc` with `<sha>~`, then `diffthis` with `unified = true` for the removed lines. For the
   whole commit: `:Gitsigns diff --commit <sha> --diff=unified`. Next step: one key for each,
   taking the hash under the cursor. mini.diff's overlay is no longer needed as a fallback.
2. **A:** first use `<leader>ga` and `<leader>ub` for a while. If reading names in a split is
   too slow for "mine or not", try blame.nvim's `virtual` view, the only ready-made blame on every
   line of the file's own window. If neither works, write the status-column version above, which is
   the layout first asked for.
3. For walking through whole commits ([FEATURE-COMMIT-VIEW.md](FEATURE-COMMIT-VIEW.md)), try
   gitsigns' diff panel before diffview-plus.

## Sources

- gitsigns.nvim: `doc/gitsigns.txt` and source (`lua/gitsigns/actions.lua`, `actions/blame.lua`,
  `current_line_blame.lua`, `unified.lua`, `config.lua`) at commit `1e9d0fb`, as installed on
  Linux. Tested headless there with `show`, `change_base`, `diffthis` (unified) and `diff --commit`.
- mini.diff: [mini.nvim](https://github.com/nvim-mini/mini.nvim), `doc/mini-diff.txt`; tested headless
  with `set_ref_text` and `toggle_overlay`.
- [blame.nvim](https://github.com/FabijanZulj/blame.nvim)
- [diffview-plus.nvim](https://github.com/dlyongemallo/diffview-plus.nvim),
  [diffview.nvim](https://github.com/sindrets/diffview.nvim)
- [vim-fugitive](https://github.com/tpope/vim-fugitive), `doc/fugitive.txt`
- [agitator.nvim](https://github.com/emmanueltouzery/agitator.nvim)
- [dinhhuy258/git.nvim](https://github.com/dinhhuy258/git.nvim),
  [wsdjeg/git.nvim](https://github.com/wsdjeg/git.nvim)
- [git-blame.nvim](https://github.com/f-person/git-blame.nvim)
- [gitlineage.nvim](https://github.com/LionyxML/gitlineage.nvim)
- [neogit](https://github.com/NeogitOrg/neogit), issue #1445
- [lazygit](https://github.com/jesseduffield/lazygit),
  [lazygit.nvim](https://github.com/kdheepak/lazygit.nvim),
  [snacks.nvim](https://github.com/folke/snacks.nvim)
- [tig](https://github.com/jonas/tig), `INSTALL.adoc`
- [statuscol.nvim](https://github.com/luukvbaal/statuscol.nvim) (custom segments, no blame segment)
