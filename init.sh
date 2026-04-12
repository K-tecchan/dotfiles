#!/bin/sh

set -eu

DOTFILES_REPO="github.com/K-tecchan/dotfiles"

ghq get -u -p "$DOTFILES_REPO"
DOTFILES_DIR="$(ghq list -p "$DOTFILES_REPO")"

ln -snf "$DOTFILES_DIR/.claude" "$HOME/.claude"
ln -snf "$DOTFILES_DIR/.config" "$HOME/.config"
