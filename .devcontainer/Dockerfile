# =============================================================================
# Devcontainer for Go + Archon + Pi
# Lightweight Debian bookworm-slim base (no Microsoft images)
# =============================================================================
# Includes:
#   - Go (latest stable)
#   - Bun (Archon runtime)
#   - Node.js via nvm (Pi runtime)
#   - Git, GitHub CLI, common dev tools
# =============================================================================

FROM debian:bookworm-slim

LABEL maintainer="dev"
LABEL description="Go development with Archon + Pi support"

# Prevent interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# ---------------------------------------------------------------------------
# System packages (single layer to reduce image size)
# ---------------------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Core tools
    bash \
    ca-certificates \
    curl \
    wget \
    git \
    gnupg \
    jq \
    sudo \
    # Build essentials
    build-essential \
    make \
    # Networking / debugging
    dnsutils \
    iputils-ping \
    netcat-openbsd \
    openssh-client \
    # TUI / terminal
    less \
    vim \
	tmux \
    tree \
    unzip \
    zip \
    # Go cgo support
    gcc \
    libc6-dev \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# GitHub CLI (needed by Archon for PR workflows)
# ---------------------------------------------------------------------------
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install -y gh \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# Go (latest stable)
# ---------------------------------------------------------------------------
ENV GO_VERSION=1.24.4
RUN ARCH=$(dpkg --print-architecture) \
    && curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${ARCH}.tar.gz" \
      | tar -C /usr/local -xzf - \
    && ln -s /usr/local/go/bin/go /usr/local/bin/go \
    && ln -s /usr/local/go/bin/gofmt /usr/local/bin/gofmt

ENV GOPATH=/go
ENV PATH="${GOPATH}/bin:/usr/local/go/bin:${PATH}"

# Pre-create GOPATH and common Go tool directories
RUN mkdir -p ${GOPATH}/{bin,src,pkg} \
    && chmod -R 777 ${GOPATH}

# Install common Go dev tools
RUN go install github.com/go-delve/delve/cmd/dlv@latest \
    && go install golang.org/x/tools/gopls@latest \
    && go install golang.org/x/tools/cmd/goimports@latest \
    && go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest

# ---------------------------------------------------------------------------
# Bun (Archon runtime)
# ---------------------------------------------------------------------------
ENV BUN_INSTALL=/usr/local/bun
ENV PATH="${BUN_INSTALL}/bin:${PATH}"
RUN curl -fsSL https://bun.sh/install | bash

# ---------------------------------------------------------------------------
# Node.js via nvm (Pi runtime — lightweight, user-scoped)
# ---------------------------------------------------------------------------
ENV NVM_DIR=/usr/local/nvm
ENV NODE_VERSION=24.13.0
RUN mkdir -p ${NVM_DIR} \
    && curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash \
    && . "${NVM_DIR}/nvm.sh" \
    && nvm install ${NODE_VERSION} \
    && nvm alias default ${NODE_VERSION} \
    && nvm use default

ENV PATH="${NVM_DIR}/versions/node/v${NODE_VERSION}/bin:${PATH}"

# ---------------------------------------------------------------------------
# Pi (AI coding agent)
# ---------------------------------------------------------------------------
RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# ---------------------------------------------------------------------------
# Archon CLI (standalone binary)
# ---------------------------------------------------------------------------
RUN curl -fsSL https://archon.diy/install | bash || true

# ---------------------------------------------------------------------------
# gosu — lightweight sudo for entrypoint privilege dropping
# ---------------------------------------------------------------------------
RUN ARCH=$(dpkg --print-architecture) \
    && curl -fsSL "https://github.com/tianon/gosu/releases/latest/download/gosu-${ARCH}" -o /usr/local/bin/gosu \
    && chmod +x /usr/local/bin/gosu \
    && gosu --version

# ---------------------------------------------------------------------------
# Non-root dev user (UID 1000 matches most host setups)
# ---------------------------------------------------------------------------
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=${USER_UID}

RUN groupadd --gid ${USER_GID} ${USERNAME} 2>/dev/null || true \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} 2>/dev/null || true \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# Fix ownership of tool directories
RUN chown -R ${USERNAME}:${USERNAME} ${GOPATH} ${NVM_DIR} ${BUN_INSTALL}

# Pre-create Pi and Archon directories with correct ownership.
# These directories will be overlaid by named volumes at runtime.
# The entrypoint script re-applies ownership after volume mount.
RUN mkdir -p /home/${USERNAME}/.pi/agent/sessions \
    && mkdir -p /home/${USERNAME}/.pi/agent/extensions \
    && mkdir -p /home/${USERNAME}/.archon/workspaces \
    && mkdir -p /home/${USERNAME}/.archon/worktrees \
    && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}

# Git safe directories (root-level, for any tool running as root)
RUN git config --global --add safe.directory '*'

# Copy entrypoint (runs as root to fix volume permissions, then drops to dev user)
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Default working directory (mounted to host project)
WORKDIR /workspace

# NOTE: Do NOT set USER here — the entrypoint needs root to fix volume
# permissions on first start, then drops to dev via gosu.

# Keep container running (override in docker-compose for actual use)
CMD ["sleep", "infinity"]
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
