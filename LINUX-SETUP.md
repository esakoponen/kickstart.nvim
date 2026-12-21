# Linux / WSL setup

The same `init.lua` runs on Windows, WSL and Linux. Platform differences are handled inside it by
`has("win32")` and `has("wsl")` guards, so there is nothing to edit.

## 1. Neovim

Needs **0.13-dev or newer** (`vim.pack`, `vim.hl.hl_op`). Distro packages are far too old — Ubuntu
24.04 ships 0.9.5. Build nightly, or use the prebuilt tarball:

    curl -LO https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-x86_64.tar.gz
    sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
    sudo ln -s /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

Other ways to install a nightly (AppImage, AUR, bob, building from source) and where each puts the
binary: [INSTALLING-NEOVIM.md](INSTALLING-NEOVIM.md).

## 2. Config

    git clone <this-repo> ~/.config/nvim

`nvim-pack-lock.json`, vim.pack's record of plugin revisions, is not committed, so a fresh clone
installs each plugin's latest revision. Run `:packupdate` on every machine now and then to keep
them level.

## 3. Packages

Install these before starting Neovim with this config.

### Arch Linux

```sh
sudo pacman -Syu --needed base-devel git curl tar gzip unzip tree-sitter-cli fzf ripgrep fd python
```

- `git` clones plugins for `vim.pack`. `curl`, `tar`, `gzip` and `unzip` let Mason download and
  unpack tools such as `clangd` and `codelldb`. [Mason requirements](https://github.com/mason-org/mason.nvim#requirements)
- `nvim-treesitter` uses the `tree-sitter` executable from `tree-sitter-cli` (0.26.1 or later) and
  the C compiler from `base-devel` to build parsers. [nvim-treesitter requirements](https://github.com/nvim-treesitter/nvim-treesitter#requirements) · [Arch package](https://archlinux.org/packages/extra/x86_64/tree-sitter-cli/)
- `fzf`, `ripgrep` and `fd` power file and text search. Mason uses Python virtual environments for
  tools such as `debugpy` and `clang-format`.

Mason uses `node` and `npm` to install Pyright, the web language servers, and tools such as
Prettier and Stylelint. If you already manage Node with `nvm`, check that both `node --version`
and `npm --version` work in the shell that launches Neovim. For a system installation, use pacman.

```sh
sudo pacman -Syu --needed nodejs npm
```

This config asks Mason to install its full tool list at startup. Install the Ruby and .NET
prerequisites before the first run, and the Elixir, Erlang and Rust toolchains to run the
corresponding tools.

```sh
sudo pacman -Syu --needed ruby dotnet-sdk-10.0 elixir rebar3 rustup
rustup default stable
rustup component add rustfmt clippy rust-src
```

`ruby` pulls in `rubygems` for `ruby-lsp` and `rubocop`. `dotnet-sdk-10.0` provides the SDK and
runtime for `csharp-ls`. `rebar3` also pulls in Erlang components such as Dialyzer. See
[LANGUAGE-RUNTIMES.md](LANGUAGE-RUNTIMES.md) for what each toolchain provides.

For `clipboard=unnamedplus` on a desktop, install the clipboard tool for your session.

```sh
# Wayland
sudo pacman -Syu --needed wl-clipboard

# X11
sudo pacman -Syu --needed xclip
```

### Debian / Ubuntu

    sudo apt install build-essential git curl unzip fzf ripgrep fd-find

`build-essential` provides the C compiler. Install
[Tree-sitter CLI 0.26.1 or later](https://github.com/tree-sitter/tree-sitter/releases) and ensure
`tree-sitter --version` works before starting Neovim.

Ubuntu names the fd binary `fdfind`; link it so fzf-lua finds it:

    mkdir -p ~/.local/bin && ln -s "$(which fdfind)" ~/.local/bin/fd

## 4. WSL only

    sudo apt install wl-clipboard wslu

- **wl-clipboard** — makes `clipboard=unnamedplus` share the Windows clipboard. WSLg sets
  `$WAYLAND_DISPLAY`, which is the first provider Neovim looks for.
- **wslu** — provides `wslview`, which `<leader>up` uses to open the markdown preview in your
  Windows browser. On plain Linux this is unnecessary; the config falls back to `default`.

## 5. First run

    nvim

vim.pack lists the plugins it is about to install and asks to proceed. Answer **Yes** and leave
Neovim open while Tree-sitter compiles its parsers and Mason installs the servers, formatters and
debug adapters. Check their status when they finish.

    :checkhealth nvim-treesitter mason
    :Mason

If the first run failed before you installed the prerequisites, restart Neovim and run
`:MasonToolsInstall` to retry missing tools. Use `:MasonLog` to inspect any remaining install
failures. Tree-sitter retries missing parsers on startup. If an installed parser needs to be
refreshed, run `:TSUpdate`.

Mason's health report also checks optional tools. Warnings for `wget` when `curl` is available,
system `pip` when Python virtual environments work, and toolchains such as Java and Go can be
ignored for this config's current tool list.

## 6. Language runtimes, as needed

| Language | Needs |
|---|---|
| JS/TS, prettier | `nodejs npm` |
| Python | `python3 python3-venv` |

Ruby, C#, Elixir, Erlang and Rust need version-specific toolchains (apt's Elixir and Erlang are
too old); see [LANGUAGE-RUNTIMES.md](LANGUAGE-RUNTIMES.md) for Windows, Ubuntu and Arch.

## What differs from Windows

- **Erlang gets a language server.** `elp` ships Linux binaries only, so `init.lua` enables it
  whenever `has("win32")` is 0 — WSL included. On Windows there is still no Erlang server.
- **The shell is bash**, not PowerShell; the pwsh block skips itself.
- **Sessions, undo history and the remembered colorscheme are per-machine** — they live in
  `stdpath("state")`, so the two installs keep separate state. Expected, not a fault.
- **Icons stay ASCII** unless you point the terminal at a Nerd Font, then set
  `mini.icons` `style = "glyph"`.
