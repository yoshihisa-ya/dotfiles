FROM docker.io/library/archlinux:latest
RUN pacman -Syu --noconfirm git make openssh tmux unzip zsh && pacman -Scc --noconfirm
RUN useradd -m tester
USER tester
WORKDIR /home/tester
