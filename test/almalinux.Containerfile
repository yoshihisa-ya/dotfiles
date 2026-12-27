ARG VERSION
FROM docker.io/library/almalinux:${VERSION}
RUN dnf install -y gcc git make openssh-clients tmux unzip zsh && dnf clean all
# ホストの AppArmor の curl 用プロファイルはコンテナ内にも適用され、 /etc/pki を読めない。
# 許可されている場所に証明書を複製する
RUN install -Dm644 /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem /usr/local/share/ca-certificates/ca-bundle.crt
ENV CURL_CA_BUNDLE=/usr/local/share/ca-certificates/ca-bundle.crt
RUN useradd -m tester
USER tester
WORKDIR /home/tester
