# dotfiles
My dotfiles.

## platform
Arch Linux での利用を中心としています。
自宅サーバや、職場の WSL2 環境で Debian bullseye を利用しているので、 Debian bullseye でもターミナルやエディタ関連は動作します。
ごく一部の環境で FreeBSD を利用してるので、 FreeBSD でも動作する可能性が有ります。
macOS 及び (WSL2を除く)Microsoft Windows は一切考慮しておらず、動作しません。

## install
dotfiles の管理には [chezmoi](https://www.chezmoi.io/) を利用しています。

```
$ sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply yoshihisa-ya
```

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
