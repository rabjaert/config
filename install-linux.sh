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
#   - Terraform, gcloud and cloud-sql-proxy
# With sudo, from AWS: AWS CLI v2 (/usr/local) and the Session Manager plugin.
# and from apt: tmux, git, ripgrep, fzf, fd, jq, a C compiler, node/npm, unzip etc.
# pass, gnupg and docker-credential-pass, so Docker keeps its logins in pass.
# psql 18 comes from PostgreSQL's own apt repository (with its signing key).
#
# It also copies this config to ~/.config/nvim (unless it is already there) and
# links extras/tmux.conf to ~/.config/tmux/tmux.conf, backing up existing ones.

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
  x86_64)  NVIM_ARCH="x86_64"; TS_ARCH="x64"; AWS_ARCH="x86_64"; SSM_ARCH="ubuntu_64bit"; GO_ARCH="amd64"; GCLOUD_ARCH="x86_64" ;;
  aarch64|arm64) NVIM_ARCH="arm64"; TS_ARCH="arm64"; AWS_ARCH="aarch64"; SSM_ARCH="ubuntu_arm64"; GO_ARCH="arm64"; GCLOUD_ARCH="arm" ;;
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

echo "==> Terraform"
TF_VERSION="$(curl -fsS https://checkpoint-api.hashicorp.com/v1/check/terraform | jq -r .current_version)"
TF_ZIP="terraform_${TF_VERSION}_linux_${GO_ARCH}.zip"
TF_TMP="$(mktemp -d)"
curl -fL -o "$TF_TMP/$TF_ZIP" "https://releases.hashicorp.com/terraform/${TF_VERSION}/${TF_ZIP}"
curl -fsS "https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_SHA256SUMS" \
  | grep " ${TF_ZIP}\$" | (cd "$TF_TMP" && sha256sum -c -)
unzip -oq "$TF_TMP/$TF_ZIP" terraform -d "$TF_TMP"
install -m 755 "$TF_TMP/terraform" "$BIN/terraform"
rm -rf "$TF_TMP"

echo "==> gcloud"
# Update an existing install with: gcloud components update
if [ ! -x "$OPT/google-cloud-sdk/bin/gcloud" ]; then
  curl -fL "https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-${GCLOUD_ARCH}.tar.gz" \
    | tar -xz -C "$OPT"
fi
for tool in gcloud gsutil bq; do
  ln -sf "$OPT/google-cloud-sdk/bin/$tool" "$BIN/$tool"
done

echo "==> cloud-sql-proxy"
CSP_VERSION="$(curl -fsS https://api.github.com/repos/GoogleCloudPlatform/cloud-sql-proxy/releases/latest | jq -r .tag_name)"
CSP_TMP="$(mktemp)"
curl -fL -o "$CSP_TMP" \
  "https://storage.googleapis.com/cloud-sql-connectors/cloud-sql-proxy/${CSP_VERSION}/cloud-sql-proxy.linux.${GO_ARCH}"
install -m 755 "$CSP_TMP" "$BIN/cloud-sql-proxy"
rm -f "$CSP_TMP"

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
# a link, so a git pull in ~/.config/nvim updates tmux too
TMUX_SRC="$HOME/.config/nvim/extras/tmux.conf"
TMUX_DST="$HOME/.config/tmux/tmux.conf"
mkdir -p "$HOME/.config/tmux"
if [ "$(readlink "$TMUX_DST" 2>/dev/null)" != "$TMUX_SRC" ]; then
  if [ -e "$TMUX_DST" ] || [ -L "$TMUX_DST" ]; then
    mv "$TMUX_DST" "$TMUX_DST.bak.$(date +%s)"
  fi
  ln -s "$TMUX_SRC" "$TMUX_DST"
fi

echo
echo "Done. Versions:"
"$BIN/nvim" --version | head -1
"$BIN/tree-sitter" --version
node --version
tmux -V
psql --version
aws --version
echo "session-manager-plugin $(session-manager-plugin --version)"
"$BIN/terraform" version | head -1
"$BIN/gcloud" --version | head -1
"$BIN/cloud-sql-proxy" --version
echo
echo "Open a new shell (or run: source ~/.bashrc), then start nvim."
echo "First launch installs plugins, parsers and language servers."
echo
echo "For Google Cloud: gcloud auth login && gcloud auth application-default login"
echo
echo "For Docker logins in pass, once per machine: gpg --full-generate-key,"
echo "pass init <your gpg key id>, and set \"credsStore\": \"pass\" in ~/.docker/config.json."
