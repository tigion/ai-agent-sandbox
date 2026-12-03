# Base image with system tools, Node.js, and ...
FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

# Terminal colors
ENV TERM=xterm-256color
ENV COLORTERM=truecolor

# Tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    bash \
    jq \
    ripgrep \
    fd-find \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

# Node.js
RUN curl -fsSL https://deb.nodesource.com/setup_26.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
