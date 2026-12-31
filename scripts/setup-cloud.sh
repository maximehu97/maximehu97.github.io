#!/usr/bin/env bash
set -euo pipefail

HUGO_VERSION="0.173.2"
BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"
export PATH="$BIN_DIR:$PATH"

# 1. Ensure the hugo-theme-icy submodule is initialized
if [ ! -f "themes/hugo-theme-icy/theme.toml" ]; then
  echo "[setup-cloud] Initializing git submodules..."
  git submodule update --init --recursive --depth 1
fi

# 2. Install Hugo (standard edition) on Linux cloud sandboxes if missing or older
need_hugo=1
if command -v hugo >/dev/null 2>&1; then
  current_ver="$(hugo version | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' | head -n1 | tr -d 'v' || true)"
  if [ "$current_ver" = "$HUGO_VERSION" ]; then
    need_hugo=0
  fi
fi

if [ "$need_hugo" -eq 1 ] && [ "$(uname -s)" = "Linux" ]; then
  arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64) hugo_arch="amd64" ;;
    aarch64|arm64) hugo_arch="arm64" ;;
    *) echo "[setup-cloud] Unsupported arch: $arch" >&2; exit 1 ;;
  esac

  url="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-${hugo_arch}.tar.gz"
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  echo "[setup-cloud] Downloading Hugo v${HUGO_VERSION} (${hugo_arch})..."
  curl -fsSL "$url" -o "$tmp_dir/hugo.tar.gz"
  tar -xzf "$tmp_dir/hugo.tar.gz" -C "$tmp_dir" hugo
  install -m 0755 "$tmp_dir/hugo" "$BIN_DIR/hugo"

  # Also expose on /usr/local/bin when permitted so non-login shells find hugo
  if [ -w /usr/local/bin ]; then
    ln -sf "$BIN_DIR/hugo" /usr/local/bin/hugo
  elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    sudo ln -sf "$BIN_DIR/hugo" /usr/local/bin/hugo
  fi
fi

echo "[setup-cloud] Ready: $(hugo version)"
