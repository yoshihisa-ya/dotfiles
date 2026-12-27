#!/usr/bin/env bash
# nvim を実際の設定で検証する。プラグインを取得するので、 check.sh とは分けている
set -euxo pipefail

cd "$(dirname "$0")/.."
HOME=$(mktemp -d)
export HOME PATH="$HOME/.local/bin:$PATH"
trap 'rm -rf "$HOME"' EXIT

make dotfiles nvim

cp .config/nvim/lazy-lock.json "$HOME/lazy-lock.json"
nvim --headless "+Lazy! restore" +qa
git diff --no-index "$HOME/lazy-lock.json" .config/nvim/lazy-lock.json # lazy-lock.json に更新漏れが無いこと

# ファイルを開き、イベントを起こして、後回しにしたプラグインも読み込む
# nvim は設定にエラーがあっても成功扱いで終わるので、出力で判定する
# パーサーの導入が再び始まった場合も、1回目に失敗しているので失敗とする
nvim --headless test/check-nvim.sh "+doautocmd User VeryLazy" "+doautocmd InsertEnter" "+sleep 1" +qa 2>&1 | tee "$HOME/nvim.log"
if grep -E '^Error|Failed to run|nvim-treesitter/install' "$HOME/nvim.log"; then exit 1; fi
