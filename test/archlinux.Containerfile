FROM docker.io/library/archlinux:latest
RUN pacman -Syu --noconfirm make unzip zsh && pacman -Scc --noconfirm
RUN useradd -m tester
USER tester
WORKDIR /home/tester
