# Setup guide: Mac + Lima VM

Neovim and all its tools run **inside the Lima VM**. The **Mac** only runs
the terminal window you look at. So: almost everything is installed in Lima,
very little on the Mac.

```
┌──────────────── Mac ────────────────┐
│  Ghostty (terminal, font, clipboard)│
│   └── limactl shell  ──────────────────▶ ┌──────── Lima VM ────────┐
└─────────────────────────────────────┘    │ tmux                    │
                                           │  └── Neovim + plugins   │
                                           │      language servers   │
                                           │      git, rg, fzf, fd   │
                                           │      tree-sitter, node  │
                                           └─────────────────────────┘
```

---

## Part 1: On the Mac

### 1.1 Install Ghostty

```sh
brew install --cask ghostty
```

Ghostty gives you 24-bit colour (so the theme looks right) and OSC 52, which
lets copies made inside the VM land in your Mac clipboard.

### 1.2 Configure Ghostty and install the font

With the repo cloned to `~/.config/nvim` on the Mac, one script does it:

```sh
bash ~/.config/nvim/install-mac.sh
```

It installs the Iosevka font (and Ghostty and the command-line tools, if
missing), links `extras/ghostty.conf` and `extras/tmux.conf` into place,
and adds the prompt colours in `extras/fleury.zsh` to `~/.zshrc`. The
Ghostty config has the font, the fleury colours, a slightly see-through
window and the drop-down terminal on Cmd+`. Edit it in the repo; Ghostty
reloads it with Cmd+Shift+,.

### 1.3 Teach the VM about Ghostty (once)

Ghostty sets `TERM=xterm-ghostty`, which Ubuntu doesn't know. Without this
you get "unknown terminal" errors in the VM:

```sh
infocmp -x xterm-ghostty | limactl shell default tic -x -
```

Replace `default` with your VM's name (`limactl list` shows it).

### 1.4 Get the config into the VM

Lima mounts your Mac home folder **read-only** inside the VM by default, so
unzip the config somewhere in your Mac home, e.g. `~/nvim-config/nvim`. The
VM can then read it from the same path.

That's all on the Mac. **Nothing else** (no Neovim, no brew packages) is
needed there.

---

## Part 2: Inside the Lima VM

Open Ghostty and enter the VM:

```sh
limactl shell default
```

### 2.1 Run the install script

```sh
cd ~/nvim-config/nvim        # the Mac path, visible read-only in the VM
bash install-linux.sh
source ~/.bashrc
```

It installs (into `~/.local`, sudo only for apt):

| What             | Why                                         |
| ---------------- | ------------------------------------------- |
| Neovim (latest)  | the editor; apt's version is too old        |
| tree-sitter CLI  | compiles syntax parsers (must be in the VM) |
| tmux             | terminal multiplexer                        |
| git              | plugin downloads, Neogit                    |
| ripgrep, fzf, fd | fuzzy finder and project search             |
| build-essential  | C compiler for tree-sitter parsers          |
| node, npm        | runs ts_ls and prettierd                    |
| unzip, curl      | Mason downloads                             |
| rustup + rustfmt | Rust formatting (only if Rust is missing)   |

It also copies:

- the Neovim config to `~/.config/nvim`
- `extras/tmux.conf` to `~/.config/tmux/tmux.conf`

### 2.2 First launch

```sh
tmux
nvim
```

The first start takes a minute or two. In order, it installs:

1. all plugins (lazy.nvim window shows progress, press `q` when done)
2. tree-sitter parsers from `languages.lua`
3. language servers and formatters via Mason (runs in the background;
   `:Mason` shows progress)

Restart Neovim once everything is done.

### 2.3 Check that it works

| Check                   | Expect                                    |
| ----------------------- | ----------------------------------------- |
| `:checkhealth`          | no red errors for lazy, mason, treesitter |
| Open a `.ts` or `.rs`   | errors shown inline, `K` shows hover docs |
| `<space>y` on some text | text is in the Mac clipboard (Cmd-V)      |
| `Alt-n` on a line       | line moves down                           |
| `<space>f`              | fuzzy file finder opens                   |

---

## Summary

| Install on the Mac | Install in Lima                                   |
| ------------------ | ------------------------------------------------- |
| Ghostty            | everything else, via `install-linux.sh`:          |
| the Iosevka font   | Neovim, tmux, tree-sitter CLI, git, ripgrep, fzf, |
| terminfo step 1.3  | fd, C compiler, node, rustfmt, + the config files |

Language servers, formatters, parsers and plugins are never installed by
hand: they come from `languages.lua` on first launch.

---

## Troubleshooting

- **"unknown terminal type" / broken keys in the VM**: redo step 1.3.
- **Colours look washed out**: you're not in Ghostty, or tmux was started
  before the config was copied. Run `tmux kill-server` and start again.
- **`<space>y` doesn't reach the Mac clipboard**: make sure you're in
  Ghostty; inside tmux, check `tmux show -g set-clipboard` says `on`.
- **A parser fails to install**: `tree-sitter --version` must work in the VM,
  and `cc --version` too. Then `:TSUpdate`.
- **A language server is missing**: `:Mason`, find it, press `i`.
- **`ts_ls` won't start**: Node may be too old; `node --version` should be
  18 or newer.

## Changing things later

- **Theme**: `<space>n` cycles `ember`, `lagoon`, `cracked` and `fleury`;
  colours are in `lua/theme/palettes.lua`.
- **Languages**: `languages.lua`.
- **Keymaps**: `README.md` lists them all; press `<space>` and wait to see
  them in Neovim.
