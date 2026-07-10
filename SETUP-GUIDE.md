# Pi + Archon Setup Guide (Devcontainer)

This guide reproduces a working Pi + Archon setup inside a devcontainer from scratch. It covers installing both tools, configuring a custom OpenAI-compatible provider (Alibaba Cloud Qwen), and connecting Archon to use Pi as its default AI assistant.

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Install Pi Coding Agent](#2-install-pi-coding-agent)
3. [Configure Pi](#3-configure-pi)
4. [Set Up Custom Provider](#4-set-up-custom-provider)
5. [Install Archon](#5-install-archon)
6. [Configure Archon to Use Pi](#6-configure-archon-to-use-pi)
7. [Create Wrapper Script](#7-create-wrapper-script)
8. [Devcontainer-Specific Considerations](#8-devcontainer-specific-considerations)
9. [Create Project AGENTS.md](#9-create-project-agentsmd)
10. [Verification](#10-verification)
11. [Troubleshooting](#11-troubleshooting)

---

## 1. Prerequisites

- **Node.js** ≥ v20.6.0
- **npm** (comes with Node.js)
- **git**
- **bash** (default shell)
- **curl** or **wget** (for downloading Archon)
- **A devcontainer** with persistent home directory (recommended)

---

## 2. Install Pi Coding Agent

```bash
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
```

Verify:

```bash
pi --version
```

---

## 3. Configure Pi

### 3.1 Authentication (API Key)

Create `~/.pi/agent/auth.json` with your provider credentials:

```bash
mkdir -p ~/.pi/agent
cat > ~/.pi/agent/auth.json << 'EOF'
{
  "alibaba": {
    "type": "api_key",
    "key": "YOUR_API_KEY_HERE"
  }
}
EOF
```

For OAuth subscriptions (Anthropic, OpenAI, GitHub Copilot), run `pi` interactively and use the `/login` command instead.

### 3.2 Settings

Create `~/.pi/agent/settings.json`:

```bash
cat > ~/.pi/agent/settings.json << 'EOF'
{
  "theme": "dark",
  "defaultProvider": "alibaba",
  "defaultModel": "qwen3.7-max",
  "defaultThinkingLevel": "medium",
  "hideThinkingBlock": false
}
EOF
```

Key settings:
- `defaultProvider` — must match a provider ID from `models.json` (or a built-in like `anthropic`, `openai`)
- `defaultModel` — the model ID within that provider
- `theme` — `dark` or `light`

---

## 4. Set Up Custom Provider

If you're using a custom OpenAI-compatible endpoint (Alibaba Cloud, LM Studio, Ollama, etc.), create `~/.pi/agent/models.json`:

```bash
cat > ~/.pi/agent/models.json << 'EOF'
{
  "providers": {
    "alibaba": {
      "baseUrl": "https://ws-YOUR-HOST/compatible-mode/v1",
      "api": "openai-completions",
      "apiKey": "YOUR_API_KEY_HERE",
      "models": [
        {
          "id": "qwen3.7-max",
          "name": "Qwen 3.7 Max (Alibaba)",
          "input": ["text"]
        },
        {
          "id": "qwen3.7-plus",
          "name": "Qwen 3.7 Plus (Alibaba)",
          "input": ["text"]
        }
      ]
    }
  }
}
EOF
```

**Important:** The `apiKey` in `models.json` is used by Pi directly. The key in `auth.json` is what Archon's Pi adapter reads. Keep both in sync.

For **built-in providers** (Anthropic, OpenAI, Google, etc.), you skip `models.json` — just set the API key in `auth.json` or use `/login`.

---

## 5. Install Archon

Download the Archon CLI binary:

```bash
# Check latest release at https://github.com/coleam00/Archon/releases
# Example for Linux x64:
curl -fsSL https://github.com/coleam00/Archon/releases/latest/download/archon-linux-x64 -o /usr/local/bin/archon
chmod +x /usr/local/bin/archon
```

Verify:

```bash
archon --version
```

---

## 6. Configure Archon to Use Pi

Create `~/.archon/config.yaml`:

```bash
mkdir -p ~/.archon
cat > ~/.archon/config.yaml << 'EOF'
assistants:
  pi:
    enableExtensions: true
    claudeBinaryPath: /path/to/pi        # e.g., /home/frappe/.nvm/versions/node/v24.13.0/bin/pi
    model: alibaba/qwen3.7-max           # provider/model from Pi's models.json
defaultAssistant: pi
worktree:
  baseBranch: main                       # your default branch
EOF
```

Key fields:
- `claudeBinaryPath` — **absolute path** to the `pi` binary (run `which pi` to find it)
- `enableExtensions` — `true` to load Pi extensions (recommended)
- `model` — `provider/model` format referencing Pi's configured providers
- `defaultAssistant: pi` — tells Archon to use Pi for all workflows

---

## 7. Create Wrapper Script

Archon runs in non-interactive shells (no `.bashrc` sourced). A wrapper ensures env vars are always set:

```bash
mkdir -p ~/.local/bin
PI_PATH=$(which pi)

cat > ~/.local/bin/archon << WRAPPER
#!/usr/bin/env bash
export CLAUDE_BIN_PATH=${PI_PATH}
export USER=\${USER:-$(whoami)}
export ARCHON_USER_ID=\${ARCHON_USER_ID:-$(whoami)}
exec /usr/local/bin/archon "\$@"
WRAPPER

chmod +x ~/.local/bin/archon
```

**Why a wrapper?**
- `CLAUDE_BIN_PATH` — Archon looks for this to find the AI executor binary (Pi)
- `USER` / `ARCHON_USER_ID` — Archon needs an identity for database tracking
- Non-interactive shells (how Pi's `bash` tool spawns processes) don't source `.bashrc`, so env vars in `.bashrc` alone won't work

Ensure `~/.local/bin` is in your `PATH` before `/usr/local/bin`:

```bash
# In ~/.bashrc or ~/.profile
export PATH="$HOME/.local/bin:$PATH"
```

---

## 8. Devcontainer-Specific Considerations

### 8.1 Persist Config Across Rebuilds

**Option A: Volume mounts (recommended)**

In `devcontainer.json`:

```json
{
  "mounts": [
    "source=${localEnv:HOME}/.pi,target=/home/vscode/.pi,type=bind",
    "source=${localEnv:HOME}/.archon,target=/home/vscode/.archon,type=bind"
  ]
}
```

**Option B: Copy into image via Dockerfile**

```dockerfile
# At the end of your Dockerfile, after USER vscode
COPY --chown=vscode:vscode .pi/ /home/vscode/.pi/
COPY --chown=vscode:vscode .archon/ /home/vscode/.archon/
COPY --chown=vscode:vscode .local/ /home/vscode/.local/
```

**Option C: Post-create script**

```json
{
  "postCreateCommand": "bash .devcontainer/post-create.sh"
}
```

`.devcontainer/post-create.sh`:

```bash
#!/usr/bin/env bash
set -e

# Install Pi
npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# Install Archon
curl -fsSL https://github.com/coleam00/Archon/releases/latest/download/archon-linux-x64 \
  -o /usr/local/bin/archon
chmod +x /usr/local/bin/archon

# Copy config (if committed to repo)
cp -r .pi/agent ~/.pi/ 2>/dev/null || true
cp -r .archon/config.yaml ~/.archon/ 2>/dev/null || true

# Create wrapper
mkdir -p ~/.local/bin
PI_PATH=$(which pi)
cat > ~/.local/bin/archon << WRAPPER
#!/usr/bin/env bash
export CLAUDE_BIN_PATH=${PI_PATH}
export USER=\${USER:-\$(whoami)}
export ARCHON_USER_ID=\${ARCHON_USER_ID:-\$(whoami)}
exec /usr/local/bin/archon "\$@"
WRAPPER
chmod +x ~/.local/bin/archon

# Verify
archon doctor
```

### 8.2 devcontainer.json Example

```json
{
  "name": "Pi + Archon Dev",
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/devcontainers/features/node:1": {
      "version": "20"
    }
  },
  "mounts": [
    "source=${localEnv:HOME}/.pi,target=/home/vscode/.pi,type=bind",
    "source=${localEnv:HOME}/.archon,target=/home/vscode/.archon,type=bind"
  ],
  "postCreateCommand": "bash .devcontainer/post-create.sh",
  "remoteEnv": {
    "PATH": "/home/vscode/.local/bin:${containerEnv:PATH}"
  }
}
```

### 8.3 Non-Interactive Shell Gotcha

Pi's `bash` tool runs commands non-interactively. This means:
- `.bashrc` is **not** sourced
- `.profile` is **not** sourced
- Only `PATH` and explicitly exported env vars are available

**Solutions:**
1. Use the wrapper script (recommended) — it always sets the needed vars
2. Set env vars in `/etc/environment` (sourced by all shells)
3. Pass env vars inline: `CLAUDE_BIN_PATH=/path/to/pi archon workflow run ...`

---

## 9. Create Project AGENTS.md

This file tells Pi how to use Archon workflows in your project:

```markdown
# Project Instructions

## Archon Workflows

This project uses [Archon](https://github.com/coleam00/Archon) for deterministic AI coding workflows.

The Archon CLI is at `~/.local/bin/archon` (wrapper script). Pi is configured as the default assistant.

### Running Archon Workflows

When asked to run an Archon workflow:

1. Run `archon workflow run <name> "<message>"` via bash
2. Use `--detach` to run in background
3. Use `--no-worktree` for quick tasks without git isolation
4. Monitor with `archon workflow status`
5. Check results with `archon workflow runs` or `archon workflow get <run-id>`

### Key Workflows

| Workflow | Use For |
|----------|---------|
| `archon-idea-to-pr` | End-to-end feature from idea to PR |
| `archon-piv-loop` | Plan-Implement-Validate with human-in-the-loop |
| `archon-fix-github-issue` | Fix or resolve a GitHub issue |
| `archon-smart-pr-review` | Quick adaptive PR review |
| `archon-comprehensive-pr-review` | Full 5-agent PR review |
| `archon-refactor-safely` | Safe refactoring with behavior preservation |
| `archon-assist` | General help, debugging, exploration (fallback) |

### Guidelines

- For feature ideas: `archon-idea-to-pr` or `archon-piv-loop`
- For bug fixes: `archon-fix-github-issue`
- For code review: `archon-smart-pr-review` (quick) or `archon-comprehensive-pr-review` (thorough)
- Ask user which workflow if the request is ambiguous
```

---

## 10. Verification

Run these in order:

```bash
# 1. Check Pi
pi --version

# 2. Check Archon
archon --version

# 3. Run doctor — all checks should pass
archon doctor

# 4. List available workflows
archon workflow list

# 5. Test a simple workflow
archon workflow run archon-assist --no-worktree "Say hello"

# 6. Check workflow ran successfully
archon workflow runs
```

Expected `archon doctor` output:

```
✓ Claude binary: /path/to/pi (spawns OK)
✓ Database: reachable (sqlite)
✓ Workspace: /home/user/.archon is writable
✓ Bundled defaults: 20 workflow(s), 36 command(s) loaded
All checks passed.
```

---

## 11. Troubleshooting

### API Key Error (401)

**Symptom:** `OpenAI API error (401): Incorrect API key provided`

**Cause:** The API key in `auth.json` is for a custom endpoint, but Archon's Pi adapter is sending it to OpenAI's API.

**Fix:** Ensure `models.json` has the correct `baseUrl` for your provider, and that `defaultProvider` in `settings.json` matches the provider ID in `models.json`.

```bash
# Check:
cat ~/.pi/agent/models.json     # Must have baseUrl for custom providers
cat ~/.pi/agent/settings.json   # defaultProvider must match a key in models.json
```

### CLAUDE_BIN_PATH Not Set

**Symptom:** `✗ Claude binary: CLAUDE_BIN_PATH is not set`

**Cause:** Archon can't find Pi because the env var isn't set in the non-interactive shell.

**Fix:** Use the wrapper script at `~/.local/bin/archon` (Section 7). Verify:

```bash
which archon            # Should show ~/.local/bin/archon
cat ~/.local/bin/archon # Should export CLAUDE_BIN_PATH
```

### Pi Provider: "Pi not configured"

**Symptom:** `○ Pi provider: Pi not configured`

**Cause:** Archon doesn't have API credentials for Pi's provider.

**Fix:** This is informational — if Pi's `auth.json` has the key, Archon will still work. If you see actual API errors, set the provider key:

```bash
# For standard providers:
archon ai key set anthropic   # or openai, google, etc.

# For custom providers via Pi:
# Ensure ~/.pi/agent/auth.json has the key
```

### Archon Not Found / Wrong Binary

**Symptom:** `archon: command not found` or wrapper not being used

**Fix:** Ensure `~/.local/bin` is in PATH and before `/usr/local/bin`:

```bash
echo $PATH | tr ':' '\n' | head -20
which archon  # Should be ~/.local/bin/archon
```

### Workflow Hangs or Times Out

**Symptom:** Workflow starts but never completes

**Fix:**
- Check `archon workflow status` to see if it's actually running
- Check `archon workflow get <run-id>` for error details
- Ensure Pi can reach the API endpoint: `curl -s https://your-endpoint/v1/models`
- Try with `--quiet` removed to see full logs

### Git Worktree Errors

**Symptom:** `failed to create worktree` or `branch already exists`

**Fix:**

```bash
# List active worktrees
archon isolation list

# Clean up stale worktrees
archon isolation cleanup

# Or run without isolation for simple tasks
archon workflow run archon-assist --no-worktree "your task"
```

---

## Quick Reference: File Locations

| File | Purpose |
|------|---------|
| `~/.pi/agent/settings.json` | Pi settings (provider, model, theme) |
| `~/.pi/agent/auth.json` | Pi API credentials |
| `~/.pi/agent/models.json` | Custom provider definitions |
| `~/.archon/config.yaml` | Archon config (assistant, model) |
| `~/.local/bin/archon` | Wrapper script for env vars |
| `AGENTS.md` | Project-level Pi instructions |

---

## Quick Reference: Commands

```bash
# Install
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
curl -fsSL https://github.com/coleam00/Archon/releases/latest/download/archon-linux-x64 -o /usr/local/bin/archon && chmod +x /usr/local/bin/archon

# Configure
vi ~/.pi/agent/auth.json        # API keys
vi ~/.pi/agent/settings.json    # Default provider/model
vi ~/.pi/agent/models.json      # Custom providers
vi ~/.archon/config.yaml        # Archon → Pi bridge

# Verify
archon doctor

# Use
archon workflow list
archon workflow run archon-assist "your task"
archon workflow run archon-idea-to-pr "add dark mode"
archon workflow status
archon workflow runs
```
