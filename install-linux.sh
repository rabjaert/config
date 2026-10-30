#!/usr/bin/env bash
# Installs everything this Neovim config needs inside a Linux VM (Lima's
# default Ubuntu image, or any Debian/Ubuntu). Run from inside the VM:
#
#   bash install-linux.sh
#
# Installs into ~/.local (no sudo needed except for apt):
#   - Neovim (latest stable release; apt's version is too old)
#   - tree-sitter CLI (prebuilt binary; npm's version is not supported)
#   - rustup + rustfmt, if Rust is not already installed
# With sudo, from AWS: AWS CLI v2 (/usr/local) and the Session Manager plugin.
# and from apt: tmux, git, ripgrep, fzf, fd, jq, a C compiler, node/npm, unzip etc.
# pass, gnupg and docker-credential-pass, so Docker keeps its logins in pass.
# psql 18 comes from PostgreSQL's own apt repository (with its signing key).
#
# It also copies this config to ~/.config/nvim and extras/tmux.conf to
# ~/.config/tmux/tmux.conf (backing up any existing ones).

set -euo pipefail

CONFIG_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
OPT="$HOME/.local/opt"
mkdir -p "$BIN" "$OPT"

if ! command -v apt-get >/dev/null; then
  echo "This script expects a Debian/Ubuntu VM (apt-get not found)." >&2
  exit 1
fi

case "$(uname -m)" in
  x86_64)  NVIM_ARCH="x86_64"; TS_ARCH="x64"; AWS_ARCH="x86_64"; SSM_ARCH="ubuntu_64bit" ;;
  aarch64|arm64) NVIM_ARCH="arm64"; TS_ARCH="arm64"; AWS_ARCH="aarch64"; SSM_ARCH="ubuntu_arm64" ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

echo "==> apt packages"
sudo apt-get update
sudo apt remove npm
sudo apt-get install -y \
  git curl tar gzip unzip build-essential \
  tmux ripgrep fzf fd-find jq \
  nodejs inotify-tools \
  pass gnupg golang-docker-credential-helpers

# Ubuntu names the fd binary `fdfind`; fzf-lua looks for `fd`.
if ! command -v fd >/dev/null && command -v fdfind >/dev/null; then
  ln -sf "$(command -v fdfind)" "$BIN/fd"
fi

echo "==> psql 18 (client only)"
# Debian/Ubuntu ship an older psql. This adds PostgreSQL's apt repository and
# its signing key; -y skips the "press Enter" prompt.
sudo apt-get install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
sudo apt-get install -y postgresql-client-18

echo "==> AWS CLI v2"
# apt's awscli is v1. --update replaces an existing install.
curl -fL -o /tmp/awscliv2.zip "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip"
rm -rf /tmp/aws
unzip -q /tmp/awscliv2.zip -d /tmp
sudo /tmp/aws/install --update
rm -rf /tmp/aws /tmp/awscliv2.zip

echo "==> Session Manager plugin (aws ssm start-session)"
curl -fL -o /tmp/session-manager-plugin.deb \
  "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/${SSM_ARCH}/session-manager-plugin.deb"
sudo dpkg -i /tmp/session-manager-plugin.deb
rm /tmp/session-manager-plugin.deb

echo "==> Neovim (latest stable)"
curl -fL -o /tmp/nvim.tar.gz \
  "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"
rm -rf "$OPT/nvim"
mkdir -p "$OPT/nvim"
tar -xzf /tmp/nvim.tar.gz -C "$OPT/nvim" --strip-components=1
ln -sf "$OPT/nvim/bin/nvim" "$BIN/nvim"
rm /tmp/nvim.tar.gz

echo "==> tree-sitter CLI"
curl -fL -o /tmp/tree-sitter.gz \
  "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-${TS_ARCH}.gz"
gunzip -f /tmp/tree-sitter.gz
install -m 755 /tmp/tree-sitter "$BIN/tree-sitter"
rm -f /tmp/tree-sitter

echo "==> Rust (rustfmt)"
if command -v rustup >/dev/null; then
  rustup component add rustfmt
elif [ -x "$HOME/.cargo/bin/rustup" ]; then
  "$HOME/.cargo/bin/rustup" component add rustfmt
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi

echo "==> PATH"
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [ -f "$rc" ] || continue
  grep -q 'HOME/.local/bin' "$rc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$rc"
  grep -q '.cargo/env' "$rc" || echo '[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"' >> "$rc"
done

echo "==> Config"
if [ "$CONFIG_SRC" != "$HOME/.config/nvim" ]; then
  if [ -e "$HOME/.config/nvim" ]; then
    mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak.$(date +%s)"
  fi
  mkdir -p "$HOME/.config"
  cp -r "$CONFIG_SRC" "$HOME/.config/nvim"
fi

echo "==> tmux config"
mkdir -p "$HOME/.config/tmux"
if [ -e "$HOME/.config/tmux/tmux.conf" ]; then
  mv "$HOME/.config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf.bak.$(date +%s)"
fi
cp "$CONFIG_SRC/extras/tmux.conf" "$HOME/.config/tmux/tmux.conf"

echo
echo "Done. Versions:"
"$BIN/nvim" --version | head -1
"$BIN/tree-sitter" --version
node --version
tmux -V
psql --version
aws --version
echo "session-manager-plugin $(session-manager-plugin --version)"
echo
echo "Open a new shell (or run: source ~/.bashrc), then start nvim."
echo "First launch installs plugins, parsers and language servers."
echo
echo "For Docker logins in pass, once per machine: gpg --full-generate-key,"
echo "pass init <your gpg key id>, and set \"credsStore\": \"pass\" in ~/.docker/config.json."
