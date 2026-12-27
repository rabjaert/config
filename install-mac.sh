#!/usr/bin/env bash
# Sets up this config on a Mac. Clone the repo to ~/.config/nvim, then run:
#
#   bash ~/.config/nvim/install-mac.sh
#
# Safe to run again: it only installs what is missing.
#   - with Homebrew: Neovim, tmux, git, ripgrep, fzf, fd, node, the
#     tree-sitter CLI, Ghostty and the Cascadia Mono font
#   - links extras/tmux.conf and extras/ghostty.conf into place (an existing
#     file is kept as <name>.bak.<time>)
#   - adds the prompt colours in extras/theme.zsh to ~/.zshrc
# Plugins, parsers and language servers install themselves the first time
# Neovim starts.

set -euo pipefail

CONFIG="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$CONFIG" != "$HOME/.config/nvim" ]; then
  echo "This repo must be at ~/.config/nvim (it is at $CONFIG)." >&2
  exit 1
fi
if ! command -v brew >/dev/null; then
  echo "Homebrew is needed: see https://brew.sh" >&2
  exit 1
fi

# need <command> <formula>: install the formula unless the command exists
need() {
  command -v "$1" >/dev/null || brew install "$2"
}

echo "==> Tools"
need nvim neovim
need tmux tmux
need git git
need rg ripgrep
need fzf fzf
need fd fd
need node node
command -v tree-sitter >/dev/null || brew install tree-sitter-cli || brew install tree-sitter

echo "==> Ghostty"
[ -d /Applications/Ghostty.app ] || brew install --cask ghostty

echo "==> Cascadia Mono font"
if ! ls "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -qi '^cascadiamono'; then
  brew install --cask font-cascadia-mono
fi

# link <file in the repo> <where the program looks for it>
link() {
  if [ "$(readlink "$2" 2>/dev/null)" = "$1" ]; then
    return
  fi
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] || [ -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%s)"
  fi
  ln -s "$1" "$2"
}

echo "==> Config files"
link "$CONFIG/extras/tmux.conf" "$HOME/.config/tmux/tmux.conf"
link "$CONFIG/extras/ghostty.conf" "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"

echo "==> Prompt colours"
touch "$HOME/.zshrc"
# the file was called fleury.zsh before
if grep -q 'extras/fleury.zsh' "$HOME/.zshrc"; then
  sed -i.bak 's#extras/fleury\.zsh#extras/theme.zsh#g' "$HOME/.zshrc"
fi
if ! grep -q 'extras/theme.zsh' "$HOME/.zshrc"; then
  {
    echo
    echo "# Prompt and ls colours that match the Neovim theme"
    echo '[ -f ~/.config/nvim/extras/theme.zsh ] && source ~/.config/nvim/extras/theme.zsh'
  } >> "$HOME/.zshrc"
fi

echo
echo "Done. Open a new Ghostty window, then start nvim."
echo "First launch installs plugins, parsers and language servers."
