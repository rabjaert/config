# Neovim config

**Start with `SETUP-GUIDE.md`**: step by step, what to install on
the Mac and what to install in the Lima VM.

## Where things run

Neovim, its plugins and every tool below live **inside the Lima VM**. That
includes `tree-sitter-cli`, because parsers are compiled where Neovim runs.

The **Mac** only provides the terminal window:

- A terminal with 24-bit colour and OSC 52 clipboard support:
  **Ghostty** (works out of the box) or **iTerm2** (enable *Settings >
  General > Selection > Applications in terminal may access clipboard*).
- Font: `brew install --cask font-cascadia-mono`, then select it in the terminal.
- Option as Meta, so the `Alt` bindings work:
  Ghostty: `macos-option-as-alt = true` in its config.
  iTerm2: *Profiles > Keys > Left Option key: Esc+*.

## Install in the Lima VM (Debian/Ubuntu)

Clone the repo to `~/.config/nvim` inside the VM, then:

```sh
bash ~/.config/nvim/install-linux.sh
source ~/.bashrc
nvim                     # first start installs plugins, parsers, servers
```

The script installs into `~/.local` and links `extras/tmux.conf` into place:

| Tool              | How                         | Needed by                              |
| ----------------- | --------------------------- | -------------------------------------- |
| Neovim 0.12+      | official release tarball    | everything (apt's version is too old)  |
| `tree-sitter-cli` | prebuilt release binary     | building parsers (not from npm)        |
| `tmux`            | apt                         | terminal multiplexer (config below)    |
| `git`             | apt                         | lazy.nvim, Neogit                      |
| `ripgrep`         | apt                         | fzf-lua project grep                   |
| `fzf`             | apt                         | fzf-lua                                |
| `fd`              | apt (`fd-find`, symlinked)  | fzf-lua file search                    |
| C compiler, make  | apt (`build-essential`)     | tree-sitter parsers                    |
| `node`, `npm`     | apt                         | ts_ls and prettierd (via Mason)        |
| `unzip`, `curl`   | apt                         | Mason downloads                        |
| `rustfmt`         | rustup                      | formatting Rust on save                |
| `jq`              | apt                         | reading JSON in shell scripts          |
| `pass`, `gnupg`   | apt                         | encrypted password store               |
| `docker-credential-pass` | apt (`golang-docker-credential-helpers`) | Docker logins stored in `pass` |
| `psql` 18         | PostgreSQL's apt repository | database client (no server)            |
| `terraform`       | HashiCorp release           | Terraform, and formatting it on save   |
| `gcloud`          | Google's tarball            | Google Cloud from the shell            |
| `cloud-sql-proxy` | Google's release binary     | tunnel to Cloud SQL databases          |
| AWS CLI v2        | AWS installer (`/usr/local`) | AWS from the shell (apt's is v1)      |
| Session Manager plugin | AWS `.deb`             | `aws ssm start-session`                |

## Docker logins in pass

Once per machine: `gpg --full-generate-key`, `pass init <your gpg key id>`,
and set `"credsStore": "pass"` in `~/.docker/config.json`. `docker login` then
stores tokens encrypted in `~/.password-store` instead of in plain text in
that file.

## Clipboard in the VM

The VM has no clipboard of its own, so `lua/config/options.lua` switches to
OSC 52 there: `<space>y` sends the text through the terminal to the macOS
clipboard. To paste from macOS into Neovim, use Cmd-V in the terminal.

## tmux

Start with `tmux`, or `tmux new -s work` for a named session. Prefix is
`Ctrl-a`, which pops up a menu of the keys below; `Space` in the menu waits for
any other tmux key.
In Neovim, `<space>T` lists the same keys and runs them.

| Keys                | Action                              |
| ------------------- | ----------------------------------- |
| `prefix |` / `-`    | Split side by side / top and bottom |
| `prefix h j k l`    | Move between panes                  |
| `prefix c`          | New window                          |
| `prefix 1`..`9`     | Jump to window                      |
| `prefix d`          | Detach (session keeps running)      |
| `tmux attach`       | Reattach                            |
| `prefix [`          | Copy mode (`v` select, `y` copy)    |
| `prefix r`          | Reload tmux config                  |

The config sets true colour, a short escape time (so Esc and `Alt` keys work
in Neovim) and forwards OSC 52, so copying inside tmux still reaches the Mac.

### Work sessions

One script per company in `extras/` opens a tmux session with that project's
windows (editor, shell, Claude, ...). `extras/askin` is the one for Askin; for
another company, copy it (e.g. `extras/acme`) and change the folders and
windows.

Add an alias per script to `~/.bashrc` (or `~/.zshrc`):

```sh
alias tmux-askin="~/.config/nvim/extras/askin"
```

Then `source ~/.bashrc` and run `tmux-askin`. Running it again goes back to
the same session; `tmux kill-session -t askin` starts over.

**Ghostty users:** Ghostty sets `TERM=xterm-ghostty`, which the VM doesn't
know about by default. If you see "unknown terminal" errors, copy its terminfo
into the VM once, from the Mac:

```sh
infocmp -x xterm-ghostty | limactl shell default tic -x -
```

(replace `default` with your VM's name).

## Running directly on macOS instead

Clone the repo to `~/.config/nvim`, then:

```sh
xcode-select --install
bash ~/.config/nvim/install-mac.sh
rustup component add rustfmt
```

`install-mac.sh` installs what is missing with Homebrew (Neovim, tmux, git,
ripgrep, fzf, fd, node, the tree-sitter CLI, Ghostty and the Cascadia Mono font)
and links `extras/tmux.conf` and `extras/ghostty.conf` into place. After a `git pull`,
the linked files are already up to date; run the script again only when it
has changed.

Check health with `:checkhealth`, `:Lazy`, `:Mason`, `:ConformInfo`.

## Updating a machine

`git pull` in `~/.config/nvim` updates everything that lives in the repo:
Neovim, Ghostty (colours, picture, glow) and tmux. New plugins
install themselves the next time Neovim starts. Then press Cmd+Shift+, in
Ghostty and open a new tab.

The Mac and the VM each have their own clone, so pull in both.

Run `install-mac.sh` or `install-linux.sh` again when it has changed; both are
safe to run again. Programs and fonts are only installed by those scripts.

## Theme

Rosé Pine (`rose-pine/neovim`), set up in `lua/plugins/rose-pine.lua` with
slightly lighter dim colours and italics only on comments and keywords. The
editor is see-through, so the picture from `extras/ghostty.conf` shows.

- `lua/theme.lua`: the same colours for the bars and the home screen
- `extras/ghostty.conf`: the terminal colours, picture and font
- `extras/tmux.conf`: the tmux bar
- `extras/glow.glsl`: the glow around text in Ghostty

`:` and `/` open in a box in the middle of the screen (noice.nvim; `:Noice`
shows old messages). Lines with problems get a coloured line number and a
count; the cursor's line shows the message in a bubble.

The bottom bar shows mode, git branch and repo status (`↑↓` ahead/behind,
`●` staged, `✚` changed, `?` untracked, `✖` conflicts, `≡` stashes, then
`+/-` lines added and removed in the whole repo since the last commit), the
file with its icon (teal while unsaved), the function the cursor is in
and diagnostics, then on the right
the build result, language servers, the file's added/changed/removed lines,
position and clock. CPU, memory and battery are in the tmux bar (from
`extras/sysinfo.sh`); `vim.g.stl_sysinfo = true` in `lua/config/options.lua`
shows them in Neovim too. The top bar lists open files with icon and error count;
`vim.o.showtabline = 0` in `lua/config/ui.lua` turns it off. File icons are
in `lua/config/icons.lua`.

The indent line of the block the cursor is in is lit up
(mini.indentscope). Thin bars beside the line numbers mark added, changed and removed lines
(gitsigns); `]h` and `[h` jump between them.

Starting `nvim` without a file opens the home screen (`<space>n` reopens it).

## Adding a language

Edit `languages.lua` and restart:

- `treesitter`: parser name, e.g. `"python"`
- `lsp`: server name, e.g. `"pyright"`
- `tools`: formatter from Mason, e.g. `"ruff"`
- `formatters`: which formatter runs on save, e.g. `python = { "ruff_format" }`
- `no_format_on_save`: filetypes to leave alone on save

## Keymaps (leader is Space)

### Moving and editing faster

| Keys          | Action                                                    |
| ------------- | --------------------------------------------------------- |
| `s` + 2 chars | Jump to that text on screen, then press the label (flash) |
| `daf` / `vif` | Delete a whole function / select its body (mini.ai)       |
| `cia` / `daa` | Change an argument / delete it with its comma             |
| `vac` / `ciu` | Select a class or impl / change a call's arguments        |
| `]h` / `[h`   | Next / previous changed lines (gitsigns)                  |

Brackets and quotes close themselves as you type (mini.pairs).

### Finding things (fzf-lua)

| Keys             | Action                    |
| ---------------- | ------------------------- |
| `<space>f`       | Find file                 |
| `Ctrl-p`         | Find file in git repo     |
| `<space>b`       | Switch buffer             |
| `<space>/`       | Grep project              |
| `<space>F`       | Grep project (same as /)  |
| `<space>*`       | Grep word under cursor    |
| `<space>o`       | Recent files              |
| `<space>x`       | Command palette (M-x)     |
| `<space>?`       | Search help               |
| `<space><space>` | Resume last search        |

### Files, git, build

| Keys              | Action                         |
| ----------------- | ------------------------------ |
| `-` or `<space>d` | Oil (dired-style file manager) |
| `<space>g`        | Neogit (Magit)                 |
| `<space>u`        | Undo tree                      |
| `<space>a`        | Harpoon: pin file              |
| `<space>h`        | Harpoon: menu                  |
| `<space>1`..`5`   | Harpoon: jump to file 1..5     |
| `<space>c`        | Compile (prompts for command)  |
| `<space>r`        | Recompile                      |
| `<space>k`        | Close the compile window       |
| `<space>j`        | Jump to a recent project       |
| `<space>n`        | Home screen                    |
| `]e` / `[e`       | Next / previous compile error  |

### Code (LSP)

| Keys                    | Action                                          |
| ----------------------- | ----------------------------------------------- |
| `gd` / `gD`             | Definition / declaration                        |
| `K`                     | Hover docs                                      |
| `grn` `gra` `grr` `gri` | Rename, code action, references, implementation |
| `[d` / `]d`             | Previous / next diagnostic                      |
| `<space>lr` / `la`      | Rename / code action                            |
| `<space>lf`             | Format buffer                                   |
| `<space>ld`             | Show diagnostic message                         |
| `<space>lq`             | All diagnostics in quickfix                     |
| `<space>ls` / `lS`      | Symbols in file / project                       |
| `<space>lR`             | References (fuzzy picker)                       |
| `<space>=`              | Format buffer (also runs on save)               |

### Windows, buffers, terminal

| Keys                     | Action                                       |
| ------------------------ | -------------------------------------------- |
| `Ctrl-s` / `Ctrl-q`      | Save / close window                          |
| `Ctrl-h/j/k/l`           | Move between windows                         |
| `Tab` / `Shift-Tab`      | Next / previous window                       |
| `<space>wv` / `ws`       | Split vertically / horizontally              |
| `<space>wh/wl/wj/wk`     | Resize (takes a count: `10<space>wl`)        |
| `<space>w=`              | Equalise windows                             |
| `<space>Tab`             | Alternate buffer                             |
| `<space>q`               | Close buffer                                 |
| `<space>N`               | New empty buffer                             |
| `<space>ee` / `e.` / `e,`| Oil here / in hsplit / in vsplit             |
| `<space>.`               | Set working directory to current folder      |
| `<space>tt` / `t.` / `t,`| Toggle terminal: fullscreen / bottom / right |
| `Esc` (in terminal)      | Back to normal mode                          |
| `Ctrl-q` (in terminal)   | Close terminal window                        |

Arrow keys are disabled in normal mode, use `hjkl`. In oil, `Ctrl-h` and
`Ctrl-l` keep oil's meaning (split / refresh).

### Editing

| Keys                       | Action                                  |
| -------------------------- | --------------------------------------- |
| `J` / `K` (visual)         | Move selected lines down / up           |
| `Alt-n` / `Alt-p`          | Move line(s) down / up                  |
| `Ctrl-,` or `<space>,`     | Duplicate line                          |
| `<space>s`                 | Replace word under cursor in file       |
| `<space>p` (visual)        | Paste over selection, keep yanked text  |
| `<space>y` / `<space>Y`    | Yank to system clipboard (line)         |
| `Ctrl-n`                   | Multiple cursors on next match          |
| `ysiw"` `cs"'` `ds(`       | Surround: add, change, delete           |
| `gcc` / `gc`               | Comment line / selection (built in)     |
| `<space>X`                 | Make current file executable            |

Completion (insert mode): `Ctrl-space` open, `Ctrl-n`/`Ctrl-p` move,
`Ctrl-y` accept, `Ctrl-e` close.

Pause after pressing `<space>` and which-key shows all of the above.
