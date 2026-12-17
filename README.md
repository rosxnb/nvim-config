# Neovim config

Personal Neovim (0.12) configuration, managed with [lazy.nvim](https://github.com/folke/lazy.nvim).

- `init.lua` loads the core settings and lists every plugin module.
- `lua/rosxnb/` has one file per concern: `options.lua`, `keymaps.lua`,
  `autocommands.lua`, and a module per plugin (`telescope.lua`, `latex.lua`, …).
- `lua/rosxnb/lspsettings/` holds per-server LSP settings.
- Language servers are installed by Mason (`:Mason`); servers in the list in
  `mason.lua` install themselves on first start.

`<leader>` and `<localleader>` are both **Space**.

## Keymaps

### Editing and windows

| Keys | Mode | Action |
|---|---|---|
| `kj` | insert | Leave insert mode |
| `<C-d>` / `<C-u>` | normal | Half page down / up, cursor kept centred |
| `n` `N` `*` `#` `g*` `g#` | normal | Search motions, result kept centred |
| `<leader>\` | normal | Split vertically |
| `<leader>-` | normal | Split horizontally |
| `<leader>=` / `<C-=>` | normal | Make splits equal size |
| `<leader>x` | normal | Close window |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | normal | Move to the window left / below / above / right |
| `<Up>` `<Down>` | normal | Resize window height |
| `<Left>` `<Right>` | normal | Resize window width |
| `<leader>m` | normal | Maximize / restore the current window |
| `<S-l>` / `<S-h>` | normal | Next / previous buffer |
| `<leader>bn` | normal | New tab |
| `<leader>bx` | normal | Close tab |
| `<leader>bl` / `<leader>bh` | normal | Next / previous tab |
| `∆` / `˚` (Option+J / Option+K) | normal, visual | Move line or selection down / up |
| `J` / `K` | visual | Move selection down / up |
| `<` / `>` | visual | Indent, keeping the selection |
| `p` | visual | Paste over the selection without yanking it |
| `<leader>,` | normal, visual | Toggle comment |

### Finding things (Telescope, nvim-tree)

| Keys | Action |
|---|---|
| `<leader><leader>` | Files tracked by git |
| `<leader>ff` | All files |
| `<leader>/` | Grep the project |
| `<leader>fb` | Open buffers (`dd` in the list, or `<C-d>` while typing, closes one) |
| `<leader>fo` | Recently opened files |
| `<leader>fr` | LSP references of the symbol under the cursor |
| `<leader>fp` | Projects: switch to one and find a file in it (see [Projects](#projects)) |
| `<leader>gc` / `<leader>gs` | Git commits / git status |
| `<leader>sb` | Fuzzy search in the current buffer |
| `<leader>sd` / `<leader>sD` | Diagnostics of this buffer / of everything |
| `<leader>sh` | Help tags |
| `<leader>sk` | Keymaps |
| `<leader>sc` / `<leader>sC` | Command history / commands |
| `<leader>sm` / `<leader>sM` | Marks / man pages |
| `<leader>so` | Vim options |
| `<leader>sH` | Highlight groups |
| `<leader>sa` | Autocommands |
| `<leader>sR` | Resume the last picker |
| `<leader>.` | Planets (Telescope's joke picker) |

Inside a Telescope picker: `<C-j>` / `<C-k>` move the selection, `<C-n>` /
`<C-p>` step through search history, `<Esc>` in normal mode closes it.

`<leader>e` toggles the file tree. In the tree:

| Keys | Action |
|---|---|
| `l` / `<CR>` / `o` | Open file or folder |
| `h` / `<BS>` | Close the parent folder |
| `\` / `-` | Open in a vertical / horizontal split |
| `O` | Open without the window picker |
| `P` | Go to the parent folder |
| `>` / `<` | Next / previous sibling |
| `J` / `K` | Last / first sibling |
| `a` | Create a file (end the name with `/` for a folder) |
| `r` / `e` | Rename / rename only the part before the extension |
| `<C-r>` | Rename or move: the prompt starts with the path, without the file name |
| `d` / `D` | Delete / move to trash |
| `x` / `p` | Cut / paste (moves the file) |
| `y` / `Y` / `gy` | Copy the name / relative path / absolute path to the clipboard |
| `f` / `F` | Filter / clear the filter |
| `H` / `I` | Toggle hidden / git-ignored files |
| `E` / `W` | Expand / collapse everything |
| `]e` / `[e` | Next / previous file with diagnostics |
| `R` | Refresh |
| `q` | Close the tree |

### LSP (buffers with a language server)

| Keys | Action |
|---|---|
| `gd` / `gD` | Go to definition / declaration |
| `gI` | Go to implementation |
| `gr` | References |
| `K` | Hover documentation |
| `gl` | Show the diagnostic under the cursor |
| `<leader>lj` / `<leader>lk` | Next / previous diagnostic |
| `<leader>lq` | Diagnostics in the location list |
| `<leader>la` | Code action |
| `<leader>lr` | Rename symbol |
| `<leader>lf` | Format the buffer |
| `<leader>ls` | Signature help |
| `<leader>lh` | Toggle inlay hints |
| `<leader>li` / `<leader>lI` | `:LspInfo` / `:Mason` |

### Completion (insert and command line)

| Keys | Action |
|---|---|
| `<C-Space>` | Open the completion menu |
| `<C-j>` / `<C-k>`, `<C-n>` / `<C-p>`, `<Down>` / `<Up>` | Next / previous item |
| `<C-y>` | Accept the item |
| `<C-e>` | Close the menu |
| `<C-f>` / `<C-b>` | Scroll the documentation |

### Git (gitsigns)

| Keys | Action |
|---|---|
| `]h` / `[h` | Next / previous hunk |
| `<leader>ghp` | Preview hunk |
| `<leader>ghb` | Blame the current line |
| `<leader>ghd` / `<leader>ghD` | Diff against the index / against the last commit |

### Markdown (only in Markdown buffers)

| Keys | Action |
|---|---|
| `<leader>pp` | Start / stop the live preview in the browser |
| `<leader>pr` | Toggle the rendered view in the buffer |

### LaTeX (only in `.tex` buffers)

| Keys | Action |
|---|---|
| `<leader>pp` | Start / stop the live preview in zathura |
| `<leader>tv` | Show the cursor's position in the PDF |
| Ctrl-click in zathura | Jump to that place in the source |
| `<leader>tl` | Compile once |
| `<leader>tk` | Stop a running compile |
| `<leader>te` | Show errors (quickfix list) |
| `<leader>to` | Show the compiler output |
| `<leader>tt` / `<leader>tT` | Table of contents / toggle it |
| `<leader>tc` / `<leader>tC` | Delete build files / and the PDF too |
| `<leader>ti` | Project info |
| `<leader>tm` | List the insert-mode shortcuts |
| `<leader>ta` | Context menu for the thing under the cursor (e.g. a `\cite`) |
| `dse` / `cse` / `tse` | Delete / change / star-toggle the surrounding environment |
| `dsc` / `csc` / `tsc` | Delete / change / star-toggle the surrounding command |
| `ds$` / `cs$` / `ts$` | Delete / change / cycle the surrounding math (inline ↔ display) |
| `dsd` / `csd` / `tsd` | Delete / change / toggle `\left…\right` on surrounding delimiters |
| `tsf` | Toggle `\frac{a}{b}` ↔ `a/b` |
| `ie` `ae`, `ic` `ac`, `i$` `a$`, `id` `ad`, `iP` `aP`, `im` `am` | Text objects: environment, command, math, delimiter, section, item |
| `]]` / `[[` | Next / previous section (in insert mode `]]` closes the open environment or delimiter) |
| `]m` / `[m`, `]n` / `[n` | Next / previous environment, math block |
| `%` | Jump between matching `\begin`/`\end`, delimiters |
| `` `a `` `` `b `` … | (insert) Shortcuts such as `\alpha`, `\beta`; `<leader>tm` lists them |
| `<F7>` | Turn the word under the cursor into a command |

`K` shows texlab's hover documentation (VimTeX's own `K` is replaced by the LSP one).

### Commands

| Command | Action |
|---|---|
| `:LightMode` | Light colour scheme, opaque background |
| `:DarkMode` | Dark colour scheme, transparent background |

The start screen has its own one-key shortcuts: `f` find file, `n` new file,
`r` recent files, `g` find text, `c` open the config, `l` Lazy, `q` quit.

## Projects

[project.nvim](https://github.com/DrKJeff16/project.nvim) (`lua/rosxnb/project.lua`)
keeps Neovim's working directory on the project of the file you're in: the
nearest folder above it with `.git` (or `pyproject.toml`, `stylua.toml`, …).
nvim-tree, `<leader>ff`, `<leader>/` and the other pickers all work from that
directory, so opening a file from another project moves all of them there.
Files outside any project leave the working directory alone.

Every project you work in is remembered (in
`~/.local/share/nvim/project_nvim/project_history.json`). `<leader>fp` lists
them, newest first. In that list:

| Keys | Action |
|---|---|
| `<CR>` | Switch to the project and find a file in it |
| `<C-s>` (`s` in normal mode) | Switch and grep the project |
| `<C-r>` (`r`) | Switch and list its recently opened files |
| `<C-d>` (`d`) | Remove the project from the list |

Because the working directory follows the current file, closing the file
finder without opening anything leaves you in the project of the file you're
still looking at. From the start screen, where there's no file, the switch
stays.

Roots come from those marker files only, not from language servers: none-ls
runs one client for every buffer, rooted where it first started, which would
put the working directory in the wrong project. Needs `fd` (`brew install fd`).

## Markdown

Defined in `lua/rosxnb/markdown.lua`.

- **Rendered in the buffer:**
  [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)
  draws headings, tables, checkboxes, code blocks and callouts in the terminal.
  The cursor line and insert mode show the raw text. `<leader>pr` toggles it.
- **Live preview in the browser:**
  [live-preview.nvim](https://github.com/brianhuster/live-preview.nvim) serves
  the file at `http://127.0.0.1:5500`. `<leader>pp` opens it in the default
  browser and stops it again. It updates as you type (no save needed), scrolls
  with the cursor, and renders math (KaTeX), mermaid diagrams and code
  highlighting. It is plain Lua: nothing to build, no node.
  It serves from Neovim's working directory so `../` links and images work; a
  file outside that directory is served from its own folder instead.
- **LSP:** marksman — follow links with `gd`, complete headings and file links.
- **Formatting:** prettier (through none-ls), `<leader>lf`.
- Markdown buffers wrap lines and have spell checking on.

Math inside Markdown is not rendered in the buffer (that would need the
treesitter `latex` parser and `utftex` or `latex2text`); the browser preview
renders it.

## LaTeX

Defined in `lua/rosxnb/latex.lua`, with the LSP settings in
`lua/rosxnb/lspsettings/texlab.lua`.

| Part | What it is |
|---|---|
| [VimTeX](https://github.com/lervag/vimtex) | Compiling, viewer control, motions, text objects, syntax |
| [Tectonic](https://tectonic-typesetting.github.io/) | The TeX engine, at `~/.local/bin/tectonic` |
| texlab | LSP: completion (commands, environments, `\ref`, `\cite` from `.bib` files), diagnostics |
| tex-fmt | Formatter, run by texlab on `<leader>lf` |
| zathura | PDF viewer, built with SyncTeX (see below) |

### Live preview

`<leader>pp` in a `.tex` buffer compiles the project, opens zathura at the
cursor's position once the PDF is built, and from then on recompiles on every
save of a `.tex` or `.bib` file. zathura reloads the PDF by itself.

- Press `<leader>pp` again to stop recompiling and close zathura.
- If you closed zathura yourself, `<leader>pp` reopens it; saving doesn't.
- A save made while a compile is running is compiled right after it.
- If the document doesn't compile yet, zathura opens after the first build
  that succeeds.
- Compile errors open in the quickfix list without moving the cursor, and the
  list closes once a build succeeds. Warnings (overfull boxes, undefined
  references) are listed too but don't open the list; see them with `<leader>te`.

VimTeX can't read Tectonic's errors from its log: its parser expects
pdflatex's `-file-line-error` format, which Tectonic can't write, so a broken
build would look like a success. `latex.lua` takes the errors from Tectonic's
own output instead (`error: file.tex:3: message`).

### Jumping between source and PDF

- `<leader>tv` scrolls zathura to the cursor's position (forward search).
- Ctrl-click in zathura moves Neovim to that line (inverse search). It works
  across `\input` files.

Forward search reaches the open zathura over D-Bus. macOS has no session bus,
and launchd doesn't tell other programs where the socket of Homebrew's dbus
service is, so `latex.lua` starts a private `dbus-daemon` the first time it
opens zathura, puts its address in Neovim's environment, and stops it when
Neovim exits. If `DBUS_SESSION_BUS_ADDRESS` is already set, that bus is used.
Inverse search needs no bus: zathura runs
`nvim --headless -c "VimtexInverseSearch …"`, which tells the running Neovim
to jump.

### Tectonic notes

- Packages download on the first compile that needs them (into
  `~/Library/Caches/Tectonic`); after that compiling works offline and takes
  about a second for a small document.
- It is XeTeX-based: system fonts and Unicode work directly; a template that
  only works with pdflatex may not.
- BibTeX runs automatically. For biblatex use
  `\usepackage[backend=bibtex]{biblatex}`; biber isn't installed.
- Packages that run external programs (e.g. `minted`) need `-Z shell-escape`:
  set `g:vimtex_compiler_tectonic = { options = { "--keep-logs", "--synctex",
  "-Z", "shell-escape" } }` in `latex.lua` (keep the first two, VimTeX needs them).
- `.tex` buffers wrap lines and have spell checking on.

### zathura with SyncTeX

The zathura from the earlier install was built without SyncTeX, so it couldn't
jump between source and PDF. It was rebuilt from source; the sources stay in
`~/CodeHub/Binaries`:

- `~/CodeHub/Binaries/synctex`: the SyncTeX parser, tag `2023.4(TeXLive)`,
  compiled into a static `build/lib/libsynctex.a` with a small
  `build/lib/pkgconfig/synctex.pc`. Its own meson build needs `texlua` for its
  tests and reports version 1.31, which zathura rejects (it wants the library
  ABI version, 2.0.0, as TeX Live reports it).
- `~/CodeHub/Binaries/zathura`: zathura **0.5.14**, the last release on GTK3
  with plugin ABI 7. Later releases need GTK4 (a source build on Intel macOS)
  and a new plugin ABI, which would also mean rebuilding girara and
  zathura-pdf-poppler. 0.5.14 works with the installed girara 0.4.5 and
  `/usr/local/lib/zathura/libpdf-poppler.dylib`.
- The previous binary is kept as
  `~/CodeHub/Binaries/zathura-0.5.11-nosynctex.bak`.

To rebuild:

```sh
# SyncTeX (static library)
cd ~/CodeHub/Binaries/synctex
B=$PWD/build; mkdir -p $B/obj $B/lib/pkgconfig $B/include/synctex
cc -O2 -fPIC -I. -c synctex_parser.c       -o $B/obj/synctex_parser.o
cc -O2 -fPIC -I. -c synctex_parser_utils.c -o $B/obj/synctex_parser_utils.o
ar rcs $B/lib/libsynctex.a $B/obj/*.o
cp synctex_parser.h synctex_parser_utils.h synctex_parser_advanced.h synctex_version.h $B/include/synctex/
# $B/lib/pkgconfig/synctex.pc: Version 2.0.0, Cflags -I${includedir}, Libs -L${libdir} -lsynctex -lz

# zathura
cd ~/CodeHub/Binaries/zathura && git checkout 0.5.14
PKG_CONFIG_PATH=$HOME/CodeHub/Binaries/synctex/build/lib/pkgconfig \
  meson setup build --prefix=/usr/local --buildtype=release -Dsynctex=enabled -Dtests=disabled
meson compile -C build && meson install -C build
zathura --version   # should list the pdf-poppler plugin
```

## Setting up on a new machine

1. Clone this repo to `~/.config/nvim` and start Neovim; lazy.nvim installs the
   plugins and Mason installs the language servers (including marksman and
   texlab).
2. `:MasonInstall tex-fmt stylua prettier black` for the formatters (Mason only
   installs language servers by itself).
3. Tectonic: download the release for your platform from
   <https://github.com/tectonic-typesetting/tectonic/releases> and put the
   `tectonic` binary in `~/.local/bin` (Homebrew has no prebuilt Intel build).
4. zathura with SyncTeX and the pdf-poppler plugin (see above), plus
   `dbus` from Homebrew for forward search.
5. `brew install fd` for the projects list (`<leader>fp`).
