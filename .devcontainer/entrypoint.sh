#!/usr/bin/env bash
# =============================================================================
# Container entrypoint — runs as root, fixes volume permissions, drops to dev
# =============================================================================
# Named Docker volumes may not inherit the image directory ownership.
# This script ensures the dev user can write to all mounted volumes
# (pi-data, archon-data, go-build-cache, bun-cache) on every start.
# =============================================================================
set -e

echo "[entrypoint] Fixing volume permissions..."

# Pi agent data (sessions, settings, auth, extensions)
chown -R dev:dev /home/dev/.pi 2>/dev/null || true

# Archon data (workspaces, worktrees, config)
chown -R dev:dev /home/dev/.archon 2>/dev/null || true

# Go build cache (if mounted as named volume)
chown -R dev:dev /home/dev/.cache 2>/dev/null || true

# Bun install cache (if mounted as named volume)
chown -R dev:dev /home/dev/.bun 2>/dev/null || true

echo "[entrypoint] Starting as dev user..."

# Drop privileges and execute the container command
exec gosu dev "$@"
