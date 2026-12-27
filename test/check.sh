#!/usr/bin/env bash
# dotfiles を検証する。一時的な HOME を使うので、実行した環境の ~ は変更しない
set -euxo pipefail

cd "$(dirname "$0")/.."
HOME=$(mktemp -d)
export HOME PATH="$HOME/.local/bin:$PATH"
trap 'rm -rf "$HOME"' EXIT

# .bashrc は実行時に extglob を有効にするので、構文の確認でも有効にする
for f in .bashrc .bash_profile bin/* .local/bin/*; do bash -O extglob -n "$f"; done
for f in .zshrc .zprofile; do zsh -n "$f"; done

make dotfiles
make dotfiles # 再実行しても成功すること
test -z "$(find -L "$HOME" -type l)" # リンク切れが無いこと

make nvim
nvim --clean --headless +qa
tree-sitter --version

if [ "$(uname -s)" = Linux ]; then
	make ghq
	ghq --version
fi
