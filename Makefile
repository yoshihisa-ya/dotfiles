.DEFAULT_GOAL := help

SHELL = bash

# hostname が無い環境でも他のターゲットを使えるように、参照したときだけ実行する
PACKAGE_LIST = ~/Sync/dotfiles/list/$(shell hostname -f)_packages.txt
AUR_LIST     = ~/Sync/dotfiles/list/$(shell hostname -f)_aur.txt

OS := $(shell uname -s)

# 全環境でリンクするもの
DOTFILES := \
	.bash_profile \
	.bashrc \
	.ssh/config \
	.zprofile \
	.zshrc \
	.config/nvim \
	.config/ranger \
	.config/tmux \
	.config/vim

# コンテナ (install.sh が CONTAINER=1 を渡す) ではリンクしないもの
ifndef CONTAINER
DOTFILES += \
	.config/git/config \
	.config/mpv \
	.config/wezterm
endif

# Linux だけでリンクするもの
ifeq ($(OS),Linux)
DOTFILES += .inputrc
ifndef CONTAINER
DOTFILES += \
	.gnupg/gpg-agent.conf \
	.procmailrc \
	.config/foot \
	.config/gtk-3.0/settings.ini \
	.config/mpd/mpd.conf \
	.config/mutt/mailcap \
	.config/mutt/muttrc \
	.config/mutt/oldgmail \
	.config/mutt/signature \
	.config/sway \
	.config/waybar \
	.config/wofi \
	.local/bin/pve-spice \
	.local/share/applications/pve-spice.desktop \
	bin/rsync-libvirt-images \
	bin/srpm-get
endif
endif

# $(call link,リンク元,リンク先): macOS の ln には -T がないので、実ディレクトリの有無を先に調べる
link = { if [ -d "$(2)" ] && [ ! -L "$(2)" ]; then echo "$(2): cannot link, a real directory exists" >&2; false; else ln -sfnv "$(1)" "$(2)"; fi; }

# メールのアドレスとサーバー名 (Git 管理外。書き方は README を参照)
-include config.mk
MAIL_VARS  := MAIL_SERVER MAIL_ADDR OLDGMAIL_ADDR
MAIL_FILES := $(addprefix $(HOME)/, .config/getmail/oldgmail .config/getmail/yamano .config/mutt/local)

YAY_INSTALL := yay -S --needed --noconfirm

# 全環境で同じ版を使う。更新時は版と SHA-256 を変え、 lazy-lock.json と一緒に commit する
NVIM_VERSION                    := 0.13.0
NVIM_SHA256_linux-x86_64        := c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0
NVIM_SHA256_linux-arm64         := 2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8
NVIM_SHA256_macos-arm64         := e7370c530d093f0e3091fb49a0251f541bfa2dcadc09f39acc78521e0f011c47
TREE_SITTER_VERSION             := 0.27.3
TREE_SITTER_SHA256_linux-x86_64 := 7e2749220beb2aa6cfdde777b71539bd6dfbbcaf6ad5ecf5c2fe19eeeabb2c6e
TREE_SITTER_SHA256_linux-arm64  := e6f441fac912f570d5acb20102207d72ed7dd45ce4f14db6396e1a72efbbb1e5
TREE_SITTER_SHA256_macos-arm64  := 81bf1414c73c7256cf30bf4c82a9f962b1aee49fa610ff540c5459d02fffba28
GHQ_VERSION                     := 1.12.0
GHQ_SHA256_linux-x86_64         := 160e4430014f67eceea4aa899e9dcd8c09e3944d90902ed96fd6cac916f8aad6
GHQ_SHA256_linux-arm64          := 3108a4d8a06c968bd669897a1c3d17c6af70afe015c72b982cc8f227b9c4e8e1

PLATFORM        := $(if $(filter Darwin,$(OS)),macos,linux)-$(subst aarch64,arm64,$(shell uname -m))
SHA256SUM       := $(if $(filter Darwin,$(OS)),shasum -a 256,sha256sum)
NVIM_DIR        := $(HOME)/.local/opt/nvim-$(NVIM_VERSION)
TREE_SITTER_DIR := $(HOME)/.local/opt/tree-sitter-$(TREE_SITTER_VERSION)
GHQ_DIR         := $(HOME)/.local/opt/ghq-$(GHQ_VERSION)
GHQ_NAME        := ghq_$(subst -,_,$(subst x86_64,amd64,$(PLATFORM)))

# <ディストリビューション>-<バージョン> の形で書く。 archlinux はローリングリリースなのでバージョン無し
TEST_IMAGES  := archlinux debian-13 fedora-45 almalinux-10
TEST_TARGETS := $(addprefix test-, $(TEST_IMAGES))
# install.sh だけを検証するので、 make test には含めない
INSTALL_TEST_TARGET := test-devcontainer-debian13
TEST_SCRIPT  := check.sh

define SNAPPERBOOT
[Trigger]
Operation = Upgrade
Operation = Install
Operation = Remove
Type = Path
Target = usr/lib/modules/*/vmlinuz

[Action]
Depends = rsync
Description = Backing up /boot...
When = PostTransaction
Exec = /usr/bin/rsync -a --delete /boot /.bootbackup
endef
export SNAPPERBOOT

.PHONY: help
help: ### Help
	@echo "Please use 'make <target>' where <target> is one of"
	@grep -hE '^[a-zA-Z_-]+:.*?### .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?### "}; {printf "  \033[1;34m%-15s\033[0m-- %s\n", $$1, $$2}'
	@echo ""
	@echo "Example:"
	@echo "  make pre"
	@echo "  # Setting syncthing"
	@echo "  ## sudo systemctl enable --now syncthing@${USER}.service"
	@echo "  ## http://localhost:8384/"
	@echo "  make common"
	@echo "  make snapper"
	@echo "  make (intel-gpu|amd-gpu|spice) # for desktop"
	@echo "  make [termianl|desktop]"

.PHONY: pre
pre: yay syncthing ### Pre Deploy Arch Linux

.PHONY: dotfiles
dotfiles: ### Install dotfiles
	@mkdir -p -m 700 $(HOME)/.gnupg $(HOME)/.ssh
	@mkdir -p $(sort $(dir $(addprefix $(HOME)/, $(DOTFILES))))
	@rc=0; $(foreach dotfile, $(DOTFILES), $(call link,$(abspath $(dotfile)),$(HOME)/$(dotfile)) || rc=1;) exit $$rc
ifeq ($(OS),Darwin)
	@$(call link,$(abspath .gnupg/gpg-agent.conf.darwin),$(HOME)/.gnupg/gpg-agent.conf)
endif
	test -d ${HOME}/.obj || mkdir -m 755 ${HOME}/.obj

.PHONY: list
list: ### Make installed package list
	comm -23 <(pacman -Qeqn | sort) <(pacman -Qgq base-devel | sort) > ${PACKAGE_LIST}
	pacman -Qqem > ${AUR_LIST}
	@echo
	@echo make package list done.

.PHONY: diff
diff: ### Diff installed-packages, package-list
	@comm -23 <(pacman -Qeqn | sort) <(pacman -Qgq base-devel | sort) | diff ${PACKAGE_LIST} - || :
	@pacman -Qqem | diff ${AUR_LIST} - || :

.PHONY: yay
yay: ### Install yay
	# TODO: yay が存在する場合は即exitする。
	sudo pacman -S --needed --noconfirm git go
	cd $(shell mktemp -d); git clone https://aur.archlinux.org/yay.git; cd yay; type yay || makepkg -si --noconfirm

.PHONY: syncthing
syncthing: ### Install syncthing
	type syncthing || $(YAY_INSTALL) syncthing
	@echo "Plese syncthing setting"

.PHONY: terminal # For CLI Environment
terminal: common mail rss terminal-packages ### Install packages For CLI environment
	test -d ${HOME}/.config || mkdir -m 755 ${HOME}/.config

.PHONY: nvim
nvim: $(NVIM_DIR)/bin/nvim $(TREE_SITTER_DIR)/tree-sitter ### Install Neovim and tree-sitter-cli to ~/.local
	@mkdir -p $(HOME)/.local/bin
	@$(call link,$(NVIM_DIR)/bin/nvim,$(HOME)/.local/bin/nvim)
	@$(call link,$(TREE_SITTER_DIR)/tree-sitter,$(HOME)/.local/bin/tree-sitter)

$(NVIM_DIR)/bin/nvim:
	rm -rf $(NVIM_DIR).tmp && mkdir -p $(NVIM_DIR).tmp
	curl -fL -o $(NVIM_DIR).tar.gz https://github.com/neovim/neovim/releases/download/v$(NVIM_VERSION)/nvim-$(PLATFORM).tar.gz
	echo "$(or $(NVIM_SHA256_$(PLATFORM)),$(error unsupported platform: $(PLATFORM)))  $(NVIM_DIR).tar.gz" | $(SHA256SUM) -c -
	tar xzf $(NVIM_DIR).tar.gz -C $(NVIM_DIR).tmp --strip-components=1
	rm -rf $(NVIM_DIR) && mv $(NVIM_DIR).tmp $(NVIM_DIR) && rm -f $(NVIM_DIR).tar.gz

$(TREE_SITTER_DIR)/tree-sitter:
	mkdir -p $(@D)
	curl -fL -o $@.gz https://github.com/tree-sitter/tree-sitter/releases/download/v$(TREE_SITTER_VERSION)/tree-sitter-$(subst x86_64,x64,$(PLATFORM)).gz
	echo "$(or $(TREE_SITTER_SHA256_$(PLATFORM)),$(error unsupported platform: $(PLATFORM)))  $@.gz" | $(SHA256SUM) -c -
	gunzip -c $@.gz > $@.tmp && chmod +x $@.tmp && mv $@.tmp $@ && rm -f $@.gz

.PHONY: ghq
ghq: $(GHQ_DIR)/ghq ### Install ghq to ~/.local (Linux)
	@mkdir -p $(HOME)/.local/bin
	@$(call link,$(GHQ_DIR)/ghq,$(HOME)/.local/bin/ghq)

$(GHQ_DIR)/ghq:
	mkdir -p $(@D)
	curl -fL -o $@.zip https://github.com/x-motemen/ghq/releases/download/v$(GHQ_VERSION)/$(GHQ_NAME).zip
	echo "$(or $(GHQ_SHA256_$(PLATFORM)),$(error unsupported platform: $(PLATFORM)))  $@.zip" | $(SHA256SUM) -c -
	unzip -p $@.zip $(GHQ_NAME)/ghq > $@.tmp && chmod +x $@.tmp && mv $@.tmp $@ && rm -f $@.zip

# $(call check-update,リポジトリ,版): 新しい版があるか、最新版を取得できなければ rc=1 にする
check-update = latest=$$(basename "$$(curl -fsS -o /dev/null -w '%{redirect_url}' https://github.com/$(1)/releases/latest)"); \
	if [ "$$latest" = "v$(2)" ]; then echo "$(1): v$(2) (latest)"; else echo "$(1): v$(2) -> $${latest:-unknown}"; rc=1; fi

.PHONY: check-updates
check-updates: ### Check new releases of pinned tools
	@rc=0; \
	$(call check-update,neovim/neovim,$(NVIM_VERSION)); \
	$(call check-update,tree-sitter/tree-sitter,$(TREE_SITTER_VERSION)); \
	$(call check-update,x-motemen/ghq,$(GHQ_VERSION)); \
	exit $$rc

.PHONY: test test-nvim test-shell test-install test-debian test-fedora test-almalinux $(TEST_TARGETS) $(INSTALL_TEST_TARGET)
test: $(TEST_TARGETS) ### Test dotfiles in containers (podman)

test-nvim: ### Test Neovim config in containers (podman)
	$(MAKE) test TEST_SCRIPT=check-nvim.sh

test-shell: ### Test zsh and bash startup in containers (podman)
	$(MAKE) test TEST_SCRIPT=check-shell.sh

test-install: ### Test install.sh in Dev Container image (podman)
	$(MAKE) $(INSTALL_TEST_TARGET) TEST_SCRIPT=check-install.sh

# バージョンを省くと、 TEST_IMAGES にある全てのバージョンを実行する
test-debian: $(filter test-debian-%, $(TEST_TARGETS))
test-fedora: $(filter test-fedora-%, $(TEST_TARGETS))
test-almalinux: $(filter test-almalinux-%, $(TEST_TARGETS))

# コミット前の変更も含めて渡す。 .git と config.mk は渡さない
$(TEST_TARGETS) $(INSTALL_TEST_TARGET): distro  = $(word 2, $(subst -, ,$@))
$(TEST_TARGETS) $(INSTALL_TEST_TARGET): version = $(word 3, $(subst -, ,$@))
$(TEST_TARGETS) $(INSTALL_TEST_TARGET):
	podman build -t dotfiles-$@ $(if $(version),--build-arg VERSION=$(version)) -f test/$(distro).Containerfile test
	git ls-files -z -co --exclude-standard | tar --null -T - -cf - \
		| podman run --rm -i dotfiles-$@ bash -c 'mkdir dotfiles && tar xf - -C dotfiles && dotfiles/test/$(TEST_SCRIPT)'

.PHONY: common
common:
	sudo sed -i '/^#ParallelDownloads =/s/#//' /etc/pacman.conf
	$(YAY_INSTALL) dmidecode man-db man-pages usbutils cpio mlocate cronie lsof rsync tmux whois tcpdump traceroute imagemagick wget dnsutils nmap linux-headers linux-docs nfs-utils strace gdb perf jq sysstat crash unzip ethtool lm_sensors nvme-cli
	sudo systemctl enable --now cronie.service
	sudo sed -i -e '/^HISTORY=/s/7/365/' -e 's/^SADC_OPTIONS=" *"/SADC_OPTIONS="-S XALL"/' /etc/conf.d/sysstat
	sudo systemctl enable --now sysstat.service

.PHONY: mail
mail: ### Install mail client
	$(YAY_INSTALL) isync getmail6 neomutt notmuch procmail

.PHONY: mail-config
mail-config: $(MAIL_FILES) ### Generate mail config from config.mk

$(MAIL_FILES): $(HOME)/%: %.in config.mk
	@mkdir -p -m 700 $(@D)
	umask 077; sed $(foreach v, $(MAIL_VARS), -e 's|@$(v)@|$(or $(strip $($(v))),$(error $(v) is not set in config.mk))|g') $< > $@.tmp && mv -f $@.tmp $@

.PHONY: rss
rss: ### Install rss client
	$(YAY_INSTALL) newsboat

.PHONY: terminal-packages
terminal-packages: ### Install terminal-packages
	$(YAY_INSTALL) pass pwgen dateutils dialog moreutils ranger ffmpegthumbnailer iftop rpm-tools bc bash-completion fzf global ghq peco shfmt screen wireshark-cli iperf3 porg cowsay hugo marp-cli

.PHONY: qemu-desktop
qemu-desktop: ### Install qemu-desktop packages
	$(YAY_INSTALL) qemu-desktop

.PHONY: qemu-base
qemu-base: ### Install qemu-base packages
	$(YAY_INSTALL) qemu-base

.PHONY: desktop # For GUI Environment
desktop: terminal intel-gpu xorg fonts mpd input-methods desktop-packages firefox libvirt snap-apps qemu-desktop ### Install desktop packages For GUI environment

.PHONY: intel-gpu
intel-gpu: ### Install intel iGPU tools
	$(YAY_INSTALL) mesa intel-gpu-tools intel-media-driver libva-utils

.PHONY: xorg
xorg: ### Install X Window System
	$(YAY_INSTALL) xorg-server xorg-xinit xorg-xwininfo xorg-xrandr xterm xclip arandr
	$(YAY_INSTALL) pipewire-pulse pavucontrol

.PHONY: fonts
fonts: ### Install fonts
	$(YAY_INSTALL) noto-fonts noto-fonts-cjk noto-fonts-emoji ttf-jetbrains-mono ttf-roboto-mono-nerd ttf-nerd-fonts-symbols-mono \
		xorg-mkfontscale ttf-vlgothic otf-ipafont otf-ipaexfont otf-ipamjfont ttf-dejavu ttf-sazanami

.PHONY: mpd
mpd: ### Install mpd
	$(YAY_INSTALL) mpd mpc
	test -d ${HOME}/.config/mpd || mkdir -m 755 ${HOME}/.config/mpd
	test -d ${HOME}/.config/mpd/playlists || mkdir -m 755 ${HOME}/.config/mpd/playlists

.PHONY: input-methods
input-methods: ### Install Input Method
	$(YAY_INSTALL) ibus ibus-skk skk-jisyo

.PHONY: desktop-packages
desktop-packages: ### Install desktop-packages
	$(YAY_INSTALL) sxiv yt-dlp mpv gimp obs-studio remmina freerdp wireshark-qt discord slack-desktop ticktick
	$(YAY_INSTALL) solaar redshift ddcutil # for metal machine
	# TODO: mpv rcfile

.PHONY: firefox
firefox: psd ### Install Firefox
	$(YAY_INSTALL) firefox firefox-i18n-ja

.PHONY: psd
psd: ### Install psd
	$(YAY_INSTALL) profile-sync-daemon
	# TODO: psd setting

.PHONY: libvirt
libvirt: qemu-desktop ### Install libvirt packages
	$(YAY_INSTALL) libvirt virt-manager bridge-utils dmidecode iptables-nft dnsmasq
	sudo systemctl enable --now libvirtd
	sudo usermod -aG libvirt yoshihisa # TODO: ユーザ名固定しない

.PHONY: snap
snap: ### Install snapd packages
	$(YAY_INSTALL) snapd
	sudo systemctl enable --now apparmor.service
	sudo systemctl enable --now snapd.apparmor.service
	sudo systemctl enable --now snapd.socket

.PHONY: snap-apps
snap-apps: snap ### Install snap application packages
	type joplin-desktop || sudo snap install joplin-desktop

.PHONY: snapper
snapper: ### Setting snapper
	$(YAY_INSTALL) snapper snap-pac
	grep -q '.snapshots' /etc/updatedb.conf || sudo sed -i '/^PRUNENAMES/s/"$$/ .snapshots"/' /etc/updatedb.conf
	sudo snapper -c root get-config > /dev/null || sudo snapper -c root create-config /
	sudo btrfs subvolume show /.snapshots && sudo btrfs subvolume delete /.snapshots || :
	sudo mkdir -p /.snapshots
	sudo mount /mnt
	cd /mnt && sudo btrfs subvolume create @snapshots || :
	grep -q snapshots /etc/fstab || grep 'subvol=@ ' /etc/fstab | sed -e 's/\/ /\/.snapshots/' -e 's/@/@snapshots/' | sudo tee -a /etc/fstab
	sudo umount /mnt
	sudo systemctl daemon-reload
	sudo mount -a
	sudo chmod 750 /.snapshots
	sudo snapper -c root set-config "TIMELINE_LIMIT_DAILY=7"
	sudo snapper -c root set-config "TIMELINE_LIMIT_HOURLY=10"
	sudo snapper -c root set-config "TIMELINE_LIMIT_MONTHLY=0"
	sudo snapper -c root set-config "TIMELINE_LIMIT_WEEKLY=0"
	sudo snapper -c root set-config "TIMELINE_LIMIT_YEARLY=0"
	sudo snapper -c home get-config > /dev/null || sudo snapper -c home create-config /home
	echo "$$SNAPPERBOOT" | sudo tee /etc/pacman.d/hooks/aa-bootbackup.hook
	sudo chmod +x /etc/pacman.d/hooks/aa-bootbackup.hook

.PHONY: backuppc
backuppc: ### Setting backuppc
	# TODO: backuppc setting

.PHONY: zsh
zsh:
	$(YAY_INSTALL) zsh zsh-completions zsh-syntax-highlighting zsh-autosuggestions pkgfile

.PHONY: stress
stress:
	$(YAY_INSTALL) stress
