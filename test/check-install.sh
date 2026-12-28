#!/usr/bin/env bash
# install.sh を検証する。実際の HOME を変更するので、コンテナの中だけで実行する
set -euxo pipefail

cd "$(dirname "$0")/.."
log=$(mktemp)

./install.sh
./install.sh # 再実行しても成功すること
test -z "$(find -L "$HOME" -maxdepth 3 -type l)" # リンク切れが無いこと

for c in curl fzf gcc make tmux zsh; do command -v "$c"; done
test "$(getent passwd "$(id -un)" | cut -d: -f7)" = "$(command -v zsh)"

# パーサーは install.sh で導入済みで、再び導入が始まらないこと
PATH="$HOME/.local/bin:$PATH" nvim --headless +qa 2>&1 | tee "$log"
if grep -E '^Error|nvim-treesitter/install' "$log"; then exit 1; fi

# 鍵が無くても commit でき、 push 先が HTTPS のままであること
repo=$(mktemp -d)
git -C "$repo" init -q
git -C "$repo" -c user.name=tester -c user.email=tester@example.com commit -q --allow-empty -m test
git -C "$repo" remote add origin https://github.com/example/example
test "$(git -C "$repo" remote get-url --push origin)" = https://github.com/example/example
test "$(git config push.default)" = current # 他の設定は残っていること

# GUI と gpg-agent の設定が無いこと
test ! -e "$HOME/.config/sway"
test ! -e "$HOME/.gnupg/gpg-agent.conf"

# 転送された ssh-agent を上書きしないこと
export SSH_AUTH_SOCK=/tmp/forwarded.sock TERM=xterm-256color
for sh in zsh bash; do
	"$sh" -ic 'echo "sock=$SSH_AUTH_SOCK"' </dev/null >"$log" # zsh の初回は zinit の出力も混ざる
	tail -n 1 "$log" | grep -F "sock=$SSH_AUTH_SOCK"
done
