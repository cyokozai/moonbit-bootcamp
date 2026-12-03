# MoonBit ハンズオン環境
# 公式の Docker イメージは存在しないため、公式インストーラ (cli.moonbitlang.com) で導入する。
# MoonBit のネイティブツールチェーンは Linux では x86_64 のみ提供 → compose 側で linux/amd64 を指定している。

# Node.js 22 (wasm-gc / JS バックエンドの実行に使う) を公式イメージから拝借
FROM node:22-bookworm-slim AS node

FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG USERNAME=vscode

# native バックエンド用の C コンパイラ、ウォッチ用の inotify-tools、バイナリ調査用ツール類
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get install -y --no-install-recommends \
       build-essential clang lldb \
       curl ca-certificates git \
       inotify-tools file binutils wabt \
    && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

USER ${USERNAME}
ENV MOON_HOME=/home/${USERNAME}/.moon
ENV PATH=${MOON_HOME}/bin:${PATH}

# 公式インストーラ（最新版）。バージョンを固定したい場合は README 参照
RUN curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash \
    && moon version --all

WORKDIR /workspace
