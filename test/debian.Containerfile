ARG VERSION
FROM docker.io/library/debian:${VERSION}
RUN apt-get update \
	&& apt-get install -y --no-install-recommends ca-certificates curl gcc git libc6-dev make openssh-client tmux unzip zsh \
	&& rm -rf /var/lib/apt/lists/*
RUN useradd -m tester
USER tester
WORKDIR /home/tester
