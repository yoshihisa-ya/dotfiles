ARG VERSION
FROM mcr.microsoft.com/devcontainers/base:${VERSION}
USER vscode
WORKDIR /home/vscode
