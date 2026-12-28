# dotfiles
My dotfiles.

## platform
Arch Linux での利用を中心としています。

## install
```
$ git clone https://github.com/yoshihisa-ya/dotfiles ~/dev/src/github.com/yoshihisa-ya/dotfiles
$ cd ~/dev/src/github.com/yoshihisa-ya/dotfiles
$ make dotfiles nvim
$ make ghq # Arch Linux と macOS では不要
$ nvim --headless "+Lazy! restore" +qa
```
nvim を更新するときは、 `Makefile` の版と SHA-256 を変更して `make nvim` を実行し、動作を確認してから `lazy-lock.json` と一緒に commit してください。
版を戻して `make nvim` を実行すると、前の版に戻ります。

## Dev Container / GitHub Codespaces
`install.sh` が、コンテナの作成時に CLI 用の設定と nvim を導入します。コンテナの外では実行できません。
不足しているパッケージは、 Debian 系で `sudo` が使える場合だけ導入します。

- Codespaces: [Settings > Codespaces](https://github.com/settings/codespaces) の「Automatically install dotfiles」で、このリポジトリを選択します。
- VS Code: `dotfiles.repository` に `yoshihisa-ya/dotfiles` を設定します。
- Dev Container CLI: `devcontainer up --workspace-folder . --dotfiles-repository https://github.com/yoshihisa-ya/dotfiles`

コンテナには署名鍵が無いため、 git の設定から署名の強制を除き、 gpg-agent の設定はリンクしません。

## git
名前、メールアドレス、署名鍵はマシンごとに異なるため、リポジトリに含めていません。
新しいマシンでは `~/.config/git/local` を作成してください。作成しないと commit 出来ません。

```
$ mkdir -p ~/.config/git
$ git config --file ~/.config/git/local user.name "Your Name"
$ git config --file ~/.config/git/local user.email "you@example.com"
$ git config --file ~/.config/git/local user.signingkey "<GPG key ID>"
```

署名鍵の ID は `gpg --list-secret-keys --keyid-format=long` で確認できます。
署名しないマシンでは、 `user.signingkey` の代わりに `commit.gpgsign` を `false` に設定してください。

push には SSH を使います。 push するリポジトリは `ghq get -p` で clone するか、 HTTPS で clone した後に push 先を変更してください。

```
$ git remote set-url origin git@github.com:yoshihisa-ya/dotfiles
```

## ssh
gpg-agent を ssh-agent として利用しています。鍵はマシンごとに異なるため、 `~/.gnupg/sshcontrol` はリポジトリに含めていません。
新しいマシンでは、認証に使う鍵の keygrip を登録してください。

```
$ gpg --list-secret-keys --with-keygrip
$ echo "<keygrip>" >> ~/.gnupg/sshcontrol
```

## mail
メールアドレスとサーバー名は、 Git 管理外の `config.mk` に書き、 `make mail-config` で設定ファイルに埋め込みます。
リポジトリ直下に、次の内容で `config.mk` を作成してください。

```
MAIL_SERVER   = pop.example.com
MAIL_ADDR     = you@example.com
OLDGMAIL_ADDR = you@gmail.com
```

パスワードは `config.mk` に書かず、 `pass` に登録します。 getmail が実行時に取得します。

```
$ pass insert mail/yamano
$ pass insert mail/oldgmail
$ make dotfiles mail-config
$ getmail --rcfile yamano
```

## machine setup
Arch Linux のセットアップ手順を Wiki に掲載しています。
