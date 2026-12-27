#!/usr/bin/env bash
# zsh と bash を対話モードで起動し、エラーが表示されないことを検証する
# zsh のプラグインを取得するので、 check.sh とは分けている
set -euxo pipefail

cd "$(dirname "$0")/.."
HOME=$(mktemp -d)
export HOME TERM=xterm-256color
trap 'rm -rf "$HOME"' EXIT

make dotfiles

zsh -lic true </dev/null # 初回は zinit とプラグインを取得する
zsh -lic true </dev/null 2>"$HOME/zsh.log"
bash -lic true </dev/null 2>"$HOME/bash.log"

# 端末が無いために出る表示は除く
if grep -vE '^$|terminal|job control' "$HOME/zsh.log" "$HOME/bash.log"; then exit 1; fi
