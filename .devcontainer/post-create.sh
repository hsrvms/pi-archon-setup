#!/usr/bin/env bash
# =============================================================================
# Post-create hook — runs after the devcontainer is created
# =============================================================================
# This script runs as the `dev` user inside the container.
# It sets up Pi configuration (settings.json, models.json) from env vars
# and installs project dependencies.
# =============================================================================
set -euo pipefail

echo "=== Devcontainer post-create setup ==="

# -------------------------------------------------------------------------
# Git: trust workspace
# -------------------------------------------------------------------------
git config --global --add safe.directory /workspace 2>/dev/null || true
git config --global init.defaultBranch main 2>/dev/null || true

# -------------------------------------------------------------------------
# Go: download and tidy module dependencies
# -------------------------------------------------------------------------
if [ -f "go.mod" ]; then
  echo "[go] Downloading module dependencies..."
  go mod download
  echo "[go] Running go mod tidy..."
  go mod tidy
fi

# -------------------------------------------------------------------------
# Bun: install Archon project dependencies if present
# -------------------------------------------------------------------------
if [ -f "bun.lock" ] || [ -f "bun.lockb" ] || [ -f "package.json" ]; then
  echo "[bun] Installing dependencies..."
  bun install --frozen-lockfile 2>/dev/null || bun install
fi

# -------------------------------------------------------------------------
# Pi: ensure directories exist (entrypoint already fixed ownership)
# -------------------------------------------------------------------------
echo "[pi] Setting up agent directories..."
mkdir -p "$HOME/.pi/agent/sessions"
mkdir -p "$HOME/.pi/agent/extensions"
mkdir -p "$HOME/.pi/agent/npm"

# -------------------------------------------------------------------------
# Pi: generate settings.json from environment variables
# -------------------------------------------------------------------------
PI_SETTINGS="$HOME/.pi/agent/settings.json"
if [ ! -f "$PI_SETTINGS" ]; then
  echo "[pi] Generating settings.json from environment..."
  PROVIDER="${PI_DEFAULT_PROVIDER:-alibaba}"
  MODEL="${PI_DEFAULT_MODEL:-qwen3.7-max}"
  THINKING="${PI_DEFAULT_THINKING:-medium}"
  THEME="${PI_THEME:-dark}"
  HIDE_THINKING="${PI_HIDE_THINKING_BLOCK:-true}"

  cat > "$PI_SETTINGS" <<EOF
{
  "defaultProvider": "${PROVIDER}",
  "defaultModel": "${MODEL}",
  "defaultThinkingLevel": "${THINKING}",
  "theme": "${THEME}",
  "hideThinkingBlock": ${HIDE_THINKING},
  "compaction": {
    "enabled": true,
    "reserveTokens": 16384,
    "keepRecentTokens": 20000
  },
  "retry": {
    "enabled": true,
    "maxRetries": 3
  }
}
EOF
  echo "[pi] Created $PI_SETTINGS"
else
  echo "[pi] settings.json already exists, skipping"
fi

# -------------------------------------------------------------------------
# Pi: configure Alibaba (Qwen) as custom provider if API key is set
# -------------------------------------------------------------------------
PI_MODELS="$HOME/.pi/agent/models.json"
if [ -n "${ALIBABA_API_KEY:-}" ] && [ ! -f "$PI_MODELS" ]; then
  BASE_URL="${ALIBABA_BASE_URL:-https://ws-o846nhi5b0f0qepq.eu-central-1.maas.aliyuncs.com/compatible-mode/v1}"
  echo "[pi] Configuring Alibaba (Qwen) custom provider..."
  cat > "$PI_MODELS" <<EOF
{
  "providers": {
    "alibaba": {
      "baseUrl": "${BASE_URL}",
      "api": "openai-completions",
      "apiKey": "\$ALIBABA_API_KEY",
      "compat": {
        "supportsDeveloperRole": false,
        "supportsReasoningEffort": false,
        "thinkingFormat": "qwen"
      },
      "models": [
        {
          "id": "qwen3.7-max",
          "name": "Qwen 3.7 Max",
          "reasoning": true,
          "input": ["text"],
          "contextWindow": 262144,
          "maxTokens": 65536,
          "cost": { "input": 1.65, "output": 4.95, "cacheRead": 0, "cacheWrite": 0 }
        },
        {
          "id": "qwen-plus",
          "name": "Qwen Plus",
          "reasoning": true,
          "input": ["text"],
          "contextWindow": 131072,
          "maxTokens": 16384
        },
        {
          "id": "qwen-turbo",
          "name": "Qwen Turbo",
          "reasoning": false,
          "input": ["text"],
          "contextWindow": 131072,
          "maxTokens": 8192
        }
      ]
    }
  }
}
EOF
  echo "[pi] Created $PI_MODELS"
elif [ -f "$PI_MODELS" ]; then
  echo "[pi] models.json already exists, skipping"
fi

# -------------------------------------------------------------------------
# Archon: ensure config directories exist
# -------------------------------------------------------------------------
mkdir -p "$HOME/.archon/workspaces" "$HOME/.archon/worktrees"

# -------------------------------------------------------------------------
# Print tool versions for quick verification
# -------------------------------------------------------------------------
echo ""
echo "=== Installed tools ==="
echo "  Go:    $(go version 2>/dev/null || echo 'not found')"
echo "  Bun:   $(bun --version 2>/dev/null || echo 'not found')"
echo "  Node:  $(node --version 2>/dev/null || echo 'not found')"
echo "  Pi:    $(pi --version 2>/dev/null || echo 'not found')"
echo "  gh:    $(gh --version 2>/dev/null | head -1 || echo 'not found')"
echo "  git:   $(git --version 2>/dev/null || echo 'not found')"
echo ""
echo "=== Pi config ==="
echo "  Settings: $PI_SETTINGS"
echo "  Models:   ${PI_MODELS:-not configured}"
echo ""
echo "=== Setup complete! ==="
echo "  Run 'go run ./cmd/myapp' to start the Go app"
echo "  Run 'pi' to start Pi coding agent"
echo "  Run 'archon' to start Archon"
