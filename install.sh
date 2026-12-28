#!/usr/bin/env bash
# Dev Container と GitHub Codespaces が、コンテナの作成時に実行する
set -euo pipefail

cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH" # nvim がパーサーの導入に tree-sitter を使う

# 普段のマシンの設定を、コンテナ用の設定で上書きしない
if [ -z "${CODESPACES:-}${REMOTE_CONTAINERS:-}" ] && [ ! -e /.dockerenv ] && [ ! -e /run/.containerenv ]; then
	echo "install.sh is for containers. Use 'make dotfiles nvim' instead." >&2
	exit 1
fi

if [ "$(id -u)" -eq 0 ]; then
	sudo=()
else
	sudo=(sudo -n)
fi
can_root() { "${sudo[@]}" true 2>/dev/null; }

# <コマンド>:<パッケージ>
packages=()
for p in curl:curl fzf:fzf gcc:gcc git:git make:make tmux:tmux zsh:zsh; do
	command -v "${p%%:*}" >/dev/null || packages+=("${p#*:}")
done
if [ ${#packages[@]} -gt 0 ]; then
	if command -v apt-get >/dev/null && can_root; then
		# 一部のリポジトリの取得に失敗しても、導入できるものがあれば続ける
		"${sudo[@]}" apt-get update || :
		"${sudo[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates libc6-dev "${packages[@]}" \
			|| echo "cannot install packages: ${packages[*]}" >&2
	else
		echo "cannot install missing packages: ${packages[*]}" >&2
	fi
fi

make dotfiles nvim CONTAINER=1

# 署名鍵と SSH 鍵が無いので、署名の強制と、 push 先を SSH にする書き換えを除く
# リンクではなくコピーなので、リポジトリの設定は変わらない
git_config="$HOME/.config/git/config"
mkdir -p "$(dirname "$git_config")"
rm -f "$git_config"
cp .config/git/config "$git_config"
git config --file "$git_config" --unset commit.gpgsign
git config --file "$git_config" --unset 'url.git@github.com:.pushInsteadOf'

if command -v zsh >/dev/null && can_root; then
	"${sudo[@]}" usermod -s "$(command -v zsh)" "$(id -un)" || echo "cannot change the login shell" >&2
fi

# プラグインを取得できなくても、他の設定は使えるので失敗にしない
nvim --headless "+Lazy! restore" +qa || echo "cannot restore nvim plugins" >&2
