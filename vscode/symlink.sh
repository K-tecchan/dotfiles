#!/usr/bin/env bash
set -eu

# Nothing to link if VS Code is not installed
if ! command -v code >/dev/null 2>&1; then
  echo "VS Code (code command) not found, skipping"
  exit 0
fi

VSCODE_DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

case "$(uname -s)" in
  Darwin)
    os="mac"
    vscode_user_dir="$HOME/Library/Application Support/Code/User"
    ;;
  Linux)
    os="linux"
    vscode_user_dir="$HOME/.config/Code/User"
    ;;
  MINGW*|MSYS*|CYGWIN*)
    os="windows"
    vscode_user_dir="$APPDATA/Code/User"
    ;;
  *)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

mkdir -p "$vscode_user_dir"

# $1: source, $2: destination
link() {
  local src="$1"
  local dest="$2"

  if [ ! -e "$src" ]; then
    echo "Source not found, skipping: $src" >&2
    return
  fi

  # Back up the existing file if it is not a symlink
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak"
  fi

  ln -sfn "$src" "$dest"
  echo "Linked: $dest -> $src"
}

link "$VSCODE_DOTFILES_DIR/settings.json" "$vscode_user_dir/settings.json"
link "$VSCODE_DOTFILES_DIR/keybindings.$os.json" "$vscode_user_dir/keybindings.json"
