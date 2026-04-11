#!/bin/sh

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

ln -snf "$DOTFILES_DIR/.claude" "$HOME/.claude"
ln -snf "$DOTFILES_DIR/.config" "$HOME/.config"
