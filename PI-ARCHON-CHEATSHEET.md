# Pi + Archon Cheatsheet

> Quick reference for the Pi coding agent and Archon workflow CLI.

---

# Part 1: Pi Cheatsheet

## 1.1 Keyboard Shortcuts

### Editor — Cursor Movement

| Shortcut | Action |
|----------|--------|
| `↑` / `↓` | Move cursor up / down |
| `←` / `→` or `Ctrl+B` / `Ctrl+F` | Move cursor left / right |
| `Alt+←` / `Alt+→` or `Ctrl+←` / `Ctrl+→` | Move cursor word left / right |
| `Home` / `Ctrl+A` | Move to line start |
| `End` / `Ctrl+E` | Move to line end |
| `Ctrl+]` | Jump forward to character |
| `Ctrl+Alt+]` | Jump backward to character |
| `PageUp` / `PageDown` | Scroll by page |

### Editor — Deletion

| Shortcut | Action |
|----------|--------|
| `Backspace` | Delete character backward |
| `Delete` / `Ctrl+D` | Delete character forward |
| `Ctrl+W` / `Alt+Backspace` | Delete word backward |
| `Alt+D` / `Alt+Delete` | Delete word forward |
| `Ctrl+U` | Delete to line start |
| `Ctrl+K` | Delete to line end |
| `Ctrl+-` | Undo last edit |

### Kill Ring (Clipboard)

| Shortcut | Action |
|----------|--------|
| `Ctrl+Y` | Yank (paste) most recently deleted text |
| `Alt+Y` | Cycle through deleted text after yank |

### Input & Submission

| Shortcut | Action |
|----------|--------|
| `Enter` | Submit input |
| `Shift+Enter` / `Ctrl+J` | Insert new line (multi-line) |
| `Tab` | Tab / autocomplete |
| `Escape` | Cancel / abort |
| `Ctrl+C` | Clear editor (or copy selection) |
| `Ctrl+D` | Exit (when editor empty) |
| `Ctrl+Z` | Suspend to background |

### Session Management

| Shortcut | Action |
|----------|--------|
| `Ctrl+P` | Toggle path display / cycle model forward |
| `Ctrl+S` | Toggle sort mode |
| `Ctrl+N` | Toggle named-only filter |
| `Ctrl+R` | Rename session |
| `Ctrl+D` | Delete session (in picker) |
| `Ctrl+Backspace` | Delete session when query is empty |

### Model & Thinking

| Shortcut | Action |
|----------|--------|
| `Ctrl+L` | Open model selector |
| `Ctrl+P` | Cycle to next model |
| `Shift+Ctrl+P` | Cycle to previous model |
| `Shift+Tab` | Cycle thinking level |
| `Ctrl+T` | Collapse/expand thinking blocks |

### Display & Message Queue

| Shortcut | Action |
|----------|--------|
| `Ctrl+O` | Collapse/expand tool output |
| `Alt+Enter` | Queue follow-up message |
| `Alt+↑` | Restore queued messages to editor |
| `Enter` (while streaming) | Queue steering message |

### External & Clipboard

| Shortcut | Action |
|----------|--------|
| `Ctrl+G` | Open in external editor (`$VISUAL`/`$EDITOR`) |
| `Ctrl+V` (`Alt+V` Windows) | Paste image from clipboard |

### Tree Navigation (in `/tree`)

| Shortcut | Action |
|----------|--------|
| `Ctrl+←` / `Alt+←` | Fold branch or jump to previous segment |
| `Ctrl+→` / `Alt+→` | Unfold branch or jump to next segment |
| `Shift+L` | Edit label on selected node |
| `Shift+T` | Toggle label timestamps |
| `Ctrl+D` | Default filter |
| `Ctrl+T` | No-tools filter |
| `Ctrl+U` | User-only filter |
| `Ctrl+L` | Labeled-only filter |
| `Ctrl+A` | Show all filter |
| `Ctrl+O` / `Shift+Ctrl+O` | Cycle filter forward / backward |

### Scoped Models Selector (`/scoped-models`)

| Shortcut | Action |
|----------|--------|
| `Ctrl+S` | Save current model selection to settings |
| `Ctrl+A` | Enable all models (or matching search) |
| `Ctrl+X` | Clear all models (or matching search) |
| `Ctrl+P` | Toggle all models for current provider |
| `Alt+↑` / `Alt+↓` | Reorder model up/down in cycle |

### Selection Lists

| Shortcut | Action |
|----------|--------|
| `↑` / `↓` | Move selection |
| `PageUp` / `PageDown` | Page up/down |
| `Enter` | Confirm selection |
| `Escape` / `Ctrl+C` | Cancel selection |

---

## 1.2 Slash Commands

Type `/` in the editor to open command completion.

| Command | Description |
|---------|-------------|
| `/model` | Switch models |
| `/scoped-models` | Enable/disable models for Ctrl+P cycling |
| `/settings` | Configure thinking level, theme, message delivery, transport |
| `/login` | Connect OAuth or API-key credentials |
| `/logout` | Clear credentials |
| `/resume` | Pick from previous sessions |
| `/new` | Start a new session |
| `/name <name>` | Set session display name |
| `/session` | Show session file, ID, messages, tokens, and cost |
| `/tree` | Jump to any point in session and continue from there |
| `/fork` | Create new session from a previous user message |
| `/clone` | Duplicate current active branch into new session |
| `/compact [prompt]` | Manually compact context with optional custom instructions |
| `/copy` | Copy last assistant message to clipboard |
| `/export [file]` | Export session to HTML or JSONL |
| `/import <file>` | Import and resume a session from JSONL |
| `/share` | Upload as private GitHub gist with shareable link |
| `/reload` | Reload keybindings, extensions, skills, prompts, context files |
| `/hotkeys` | Show all keyboard shortcuts |
| `/changelog` | Display version history |
| `/trust` | Save project trust decision for future sessions |
| `/quit` | Quit pi |

Extensions register additional commands. Skills are available as `/skill:name`. Prompt templates expand via `/templatename`.

---

## 1.3 CLI Flags

```
pi [options] [@files...] [messages...]
```

### Session Options

| Flag | Description |
|------|-------------|
| `-c`, `--continue` | Continue most recent session |
| `-r`, `--resume` | Browse and select a session |
| `--session <path\|id>` | Use specific session file or partial UUID |
| `--session-id <id>` | Use exact project session ID (create if missing) |
| `--fork <path\|id>` | Fork a session into a new session |
| `--session-dir <dir>` | Custom session storage directory |
| `--no-session` | Ephemeral mode — don't save |
| `-n`, `--name <name>` | Set session display name |

### Model Options

| Flag | Description |
|------|-------------|
| `--provider <name>` | Provider (e.g., `anthropic`, `openai`, `google`) |
| `--model <pattern>` | Model ID or pattern; supports `provider/id` and `:<thinking>` |
| `--api-key <key>` | API key (overrides env vars) |
| `--thinking <level>` | `off`, `minimal`, `low`, `medium`, `high`, `xhigh` |
| `--models <patterns>` | Comma-separated patterns for Ctrl+P cycling (globs supported) |
| `--list-models [search]` | List available models with optional fuzzy search |

### Tool Options

| Flag | Description |
|------|-------------|
| `-t`, `--tools <list>` | Allowlist specific tools |
| `-xt`, `--exclude-tools <list>` | Disable specific tools |
| `-nbt`, `--no-builtin-tools` | Disable built-in tools, keep extension/custom |
| `-nt`, `--no-tools` | Disable all tools |

### Resource Options

| Flag | Description |
|------|-------------|
| `-e`, `--extension <path>` | Load extension (repeatable) |
| `--no-extensions`, `-ne` | Disable extension discovery |
| `--skill <path>` | Load skill (repeatable) |
| `--no-skills`, `-ns` | Disable skill discovery |
| `--prompt-template <path>` | Load prompt template (repeatable) |
| `--no-prompt-templates`, `-np` | Disable prompt template discovery |
| `--theme <path>` | Load theme (repeatable) |
| `--no-themes` | Disable theme discovery |
| `-nc`, `--no-context-files` | Disable AGENTS.md / CLAUDE.md loading |

### Other Options

| Flag | Description |
|------|-------------|
| `-p`, `--print` | Non-interactive: process prompt and exit |
| `--mode json` | Output all events as JSON lines |
| `--mode rpc` | RPC mode over stdin/stdout |
| `--system-prompt <text>` | Replace default system prompt |
| `--append-system-prompt <text>` | Append to system prompt (repeatable) |
| `--export <in> [out]` | Export session to HTML |
| `--verbose` | Force verbose startup |
| `-a`, `--approve` | Trust project-local files for this run |
| `-na`, `--no-approve` | Ignore project-local files for this run |
| `--offline` | Disable startup network operations |
| `-h`, `--help` | Show help |
| `-v`, `--version` | Show version |

---

## 1.4 Environment Variables

### Configuration

| Variable | Description |
|----------|-------------|
| `PI_CODING_AGENT_DIR` | Config directory (default: `~/.pi/agent`) |
| `PI_CODING_AGENT_SESSION_DIR` | Session storage directory |
| `PI_PACKAGE_DIR` | Package directory override (for Nix/Guix) |
| `PI_OFFLINE` | Disable startup network ops (`1`/`true`/`yes`) |
| `PI_SKIP_VERSION_CHECK` | Skip version update check (`1`) |
| `PI_TELEMETRY` | Override telemetry (`1`/`0`) |
| `PI_CACHE_RETENTION` | Set to `long` for extended prompt cache |
| `VISUAL` / `EDITOR` | External editor for Ctrl+G |

### Provider API Keys

| Variable | Provider |
|----------|----------|
| `ANTHROPIC_API_KEY` | Anthropic Claude |
| `ANTHROPIC_OAUTH_TOKEN` | Anthropic OAuth (alternative) |
| `OPENAI_API_KEY` | OpenAI |
| `AZURE_OPENAI_API_KEY` | Azure OpenAI |
| `AZURE_OPENAI_BASE_URL` | Azure base URL |
| `DEEPSEEK_API_KEY` | DeepSeek |
| `GEMINI_API_KEY` | Google Gemini |
| `NVIDIA_API_KEY` | NVIDIA NIM |
| `GROQ_API_KEY` | Groq |
| `CEREBRAS_API_KEY` | Cerebras |
| `XAI_API_KEY` | xAI Grok |
| `FIREWORKS_API_KEY` | Fireworks |
| `TOGETHER_API_KEY` | Together AI |
| `OPENROUTER_API_KEY` | OpenRouter |
| `AI_GATEWAY_API_KEY` | Vercel AI Gateway |
| `MISTRAL_API_KEY` | Mistral |
| `MINIMAX_API_KEY` | MiniMax |
| `KIMI_API_KEY` | Kimi For Coding |
| `CLOUDFLARE_API_KEY` | Cloudflare (Workers AI / AI Gateway) |
| `CLOUDFLARE_ACCOUNT_ID` | Cloudflare account ID |
| `AWS_PROFILE` / `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` | Amazon Bedrock |
| `AWS_REGION` | AWS region for Bedrock |
| `ZAI_API_KEY` | ZAI Coding Plan (Global) |
| `ZAI_CODING_CN_API_KEY` | ZAI Coding Plan (China) |
| `OPENCODE_API_KEY` | OpenCode Zen/Go |
| `XIAOMI_API_KEY` | Xiaomi MiMo |

---

## 1.5 Configuration Files

| File | Location | Purpose |
|------|----------|---------|
| `settings.json` | `~/.pi/agent/settings.json` | Global settings (model, theme, compaction, etc.) |
| `settings.json` | `.pi/settings.json` | Project settings (overrides global) |
| `AGENTS.md` / `CLAUDE.md` | `~/.pi/agent/` + project dirs | Context files loaded at startup |
| `SYSTEM.md` | `~/.pi/agent/` or `.pi/` | Replace default system prompt |
| `APPEND_SYSTEM.md` | `~/.pi/agent/` or `.pi/` | Append to default system prompt |
| `models.json` | `~/.pi/agent/models.json` | Custom model definitions |
| `auth.json` | `~/.pi/agent/auth.json` | OAuth tokens and API keys |
| `keybindings.json` | `~/.pi/agent/keybindings.json` | Custom keyboard shortcuts |
| `trust.json` | `~/.pi/agent/trust.json` | Project trust decisions |

### Key Settings

| Setting | Default | Description |
|---------|---------|-------------|
| `defaultProvider` | — | Default provider name |
| `defaultModel` | — | Default model ID |
| `defaultThinkingLevel` | — | `off`/`minimal`/`low`/`medium`/`high`/`xhigh` |
| `theme` | `"dark"` | Theme name |
| `externalEditor` | `$VISUAL`/`$EDITOR` | External editor command |
| `quietStartup` | `false` | Hide startup header |
| `defaultProjectTrust` | `"ask"` | Fallback trust: `ask`/`always`/`never` |
| `enabledModels` | — | Model patterns for Ctrl+P cycling |
| `sessionDir` | — | Session storage directory |
| `compaction.enabled` | `true` | Enable auto-compaction |
| `compaction.reserveTokens` | `16384` | Tokens reserved for response |
| `compaction.keepRecentTokens` | `20000` | Recent tokens to keep |
| `retry.enabled` | `true` | Auto-retry on transient errors |
| `retry.maxRetries` | `3` | Max retry attempts |
| `steeringMode` | `"one-at-a-time"` | Steering message delivery: `all`/`one-at-a-time` |
| `followUpMode` | `"one-at-a-time"` | Follow-up message delivery |
| `packages` | `[]` | npm/git packages to load |
| `extensions` | `[]` | Local extension paths |
| `skills` | `[]` | Local skill paths |
| `prompts` | `[]` | Local prompt template paths |
| `themes` | `[]` | Local theme paths |

---

## 1.6 Built-in Tools

| Tool | Name | Description |
|------|------|-------------|
| `read` | Read | Read file contents (supports text + images) |
| `write` | Write | Create or overwrite files (auto-creates directories) |
| `edit` | Edit | Exact text replacement in files |
| `bash` | Bash | Execute shell commands |
| `grep` | Grep | Search file contents (off by default) |
| `find` | Find | Find files by glob pattern (off by default) |
| `ls` | List | List directory contents (off by default) |

---

## 1.7 Editor Features

| Feature | How |
|---------|-----|
| File reference | Type `@` to fuzzy-search and include project files |
| Path completion | Press `Tab` to complete file/directory paths |
| Multi-line input | `Shift+Enter` (or `Ctrl+Enter` on Windows Terminal) |
| Paste images | `Ctrl+V` (`Alt+V` on Windows) or drag into terminal |
| Shell command | `!command` — runs and sends output to model |
| Hidden shell command | `!!command` — runs without sending output to model |
| External editor | `Ctrl+G` — opens `$VISUAL`/`$EDITOR` (e.g., `code --wait`) |
| Slash commands | Type `/` to open command autocomplete |

---

## 1.8 Customization

### Extensions

TypeScript modules that extend Pi's behavior. Placed in `~/.pi/agent/extensions/` (global) or `.pi/extensions/` (project).

**Capabilities:** Custom tools, event interception, user interaction, custom UI, custom commands, session persistence, custom rendering.

```bash
# Try without installing
pi -e ./my-extension.ts
pi -e npm:@foo/bar
```

### Skills

Self-contained capability packages loaded on-demand. Follow the [Agent Skills standard](https://agentskills.io).

| Location | Scope |
|----------|-------|
| `~/.pi/agent/skills/` | Global |
| `~/.agents/skills/` | Global (shared with other harnesses) |
| `.pi/skills/` | Project |
| `.agents/skills/` | Project (shared) |

Invoke as `/skill:name` (e.g., `/skill:brave-search`).

### Prompt Templates

Markdown snippets that expand into full prompts via `/name`.

| Location | Scope |
|----------|-------|
| `~/.pi/agent/prompts/*.md` | Global |
| `.pi/prompts/*.md` | Project |

```markdown
---
description: Review staged git changes
argument-hint: "[focus area]"
---
Review the staged changes (`git diff --cached`). Focus on:
- Bugs and logic errors
- Security issues
- Error handling gaps
```

### Themes

JSON files defining TUI colors. Built-in: `dark`, `light`.

| Location | Scope |
|----------|-------|
| `~/.pi/agent/themes/*.json` | Global |
| `.pi/themes/*.json` | Project |

Select via `/settings` or `settings.json`: `{ "theme": "my-theme" }`

---

## 1.9 Pi Packages

Packages bundle extensions, skills, prompts, and themes for sharing via npm or git.

### Commands

| Command | Description |
|---------|-------------|
| `pi install <source>` | Install package to user settings |
| `pi install <source> -l` | Install to project settings |
| `pi remove <source>` | Remove package |
| `pi uninstall <source>` | Alias for remove |
| `pi update` | Update pi only |
| `pi update --all` | Update pi + packages + reconcile git refs |
| `pi update --extensions` | Update packages only |
| `pi update --self` | Update pi only |
| `pi update --self --force` | Reinstall pi even if current |
| `pi update npm:@foo/bar` | Update one package |
| `pi list` | List installed packages |
| `pi config` | Enable/disable package resources (TUI) |

### Source Types

| Type | Format | Example |
|------|--------|---------|
| npm | `npm:pkg` or `npm:@scope/pkg@version` | `pi install npm:@foo/bar@1.0.0` |
| git | `git:host/repo@ref` or URL | `pi install git:github.com/user/repo@v1` |
| local | absolute/relative path | `pi install ./my-package` |

### Try Without Installing

```bash
pi -e npm:@foo/bar           # Temporary install for this run
pi -e git:github.com/user/repo
```

---

## 1.10 Programmatic Usage

### SDK

```typescript
import { AuthStorage, createAgentSession, ModelRegistry, SessionManager } from "@earendil-works/pi-coding-agent";

const authStorage = AuthStorage.create();
const modelRegistry = ModelRegistry.create(authStorage);
const { session } = await createAgentSession({
  sessionManager: SessionManager.inMemory(),
  authStorage,
  modelRegistry,
});

session.subscribe((event) => {
  if (event.type === "message_update") {
    process.stdout.write(event.assistantMessageEvent.delta);
  }
});

await session.prompt("What files are in the current directory?");
```

### JSON Mode

```bash
pi --mode json "Your prompt"    # All events as JSON lines to stdout
```

Useful for integrating pi into other tools or building custom UIs.

### RPC Mode

```bash
pi --mode rpc [options]         # JSON protocol over stdin/stdout
```

Commands sent as JSON to stdin; events/responses streamed to stdout.

```json
{"id": "req-1", "type": "prompt", "message": "Hello, world!"}
```

### Print Mode (Non-Interactive)

```bash
pi -p "Summarize this codebase"
cat README.md | pi -p "Summarize this"
pi -p @screenshot.png "What's in this image?"
pi --name "audit" -p "Audit this repository"
```

---

# Part 2: Archon Cheatsheet

## 2.1 Core Workflow Commands

| Command | Description |
|---------|-------------|
| `archon workflow list` | List available workflows in current directory |
| `archon workflow run <name> [msg]` | Run a workflow with optional message |
| `archon workflow status` | Show status of running/paused workflows |
| `archon workflow runs` | List recent runs for this project |
| `archon workflow runs --all` | List runs across all projects |
| `archon workflow runs --status <status>` | Filter by status (running, completed, failed, etc.) |
| `archon workflow runs --limit <n>` | Max rows (default 20) |
| `archon workflow get <run-id>` | Show detail for a single run |
| `archon workflow search [query]` | Search the workflow marketplace |
| `archon workflow install <slug>` | Install a workflow from marketplace |

---

## 2.2 Workflow Flags

| Flag | Description |
|------|-------------|
| `--detach` | Run in background, return immediately |
| `--no-worktree` | Run on branch directly without worktree isolation |
| `--branch`, `-b <name>` | Create/reuse worktree for branch |
| `--from`, `--from-branch <name>` | Create new branch from specific start point |
| `--resume` | Resume most recent failed run of the workflow |
| `--quiet`, `-q` | Reduce log verbosity to warnings/errors |
| `--verbose`, `-v` | Show debug-level output |
| `--json` | Machine-readable JSON output |
| `--cwd <path>` | Override working directory |
| `--conversation-id <id>` | Reuse stable conversation scope across runs |

---

## 2.3 Bundled Workflows

| Workflow | When to Use |
|----------|-------------|
| `archon-idea-to-pr` | End-to-end feature from idea → plan → implement → review → PR |
| `archon-piv-loop` | Plan-Implement-Validate with human-in-the-loop (interactive) |
| `archon-plan-to-pr` | Execute an existing plan end-to-end to a PR |
| `archon-feature-development` | Implement a feature from an existing plan file |
| `archon-fix-github-issue` | Fix/resolve a GitHub issue (classify → research → implement → PR) |
| `archon-smart-pr-review` | Quick adaptive PR review (routes to relevant agents only) |
| `archon-comprehensive-pr-review` | Full 5-agent parallel PR review with auto-fixes |
| `archon-refactor-safely` | Safe refactoring with behavior preservation + type-check hooks |
| `archon-architect` | Architectural sweep, complexity reduction, codebase health |
| `archon-adversarial-dev` | GAN-style adversarial development (Planner → Generator ↔ Evaluator) |
| `archon-create-issue` | Report a bug with auto-reproduction (gates on repro success) |
| `archon-resolve-conflicts` | Resolve merge conflicts on a PR |
| `archon-validate-pr` | Full E2E validation (main vs feature branch, parallel-safe) |
| `archon-interactive-prd` | Create a PRD through guided conversation |
| `archon-ralph-dag` | Ralph implementation loop from PRD (fresh context per iteration) |
| `archon-issue-review-full` | Full fix + comprehensive review pipeline for a GitHub issue |
| `archon-assist` | General help, debugging, exploration (fallback — all tools available) |
| `archon-workflow-builder` | Create a new custom workflow for your project |
| `archon-remotion-generate` | Generate or modify Remotion video compositions |
| `archon-test-loop-dag` | Test DAG workflow with loop node (demo/testing) |

### Quick Selection Guide

| I want to... | Use this |
|---|---|
| Build a feature from scratch | `archon-idea-to-pr` or `archon-piv-loop` |
| Fix a bug from a GitHub issue | `archon-fix-github-issue` |
| Review a PR quickly | `archon-smart-pr-review` |
| Review a PR thoroughly | `archon-comprehensive-pr-review` |
| Refactor without breaking things | `archon-refactor-safely` |
| Reduce codebase complexity | `archon-architect` |
| Create a product requirements doc | `archon-interactive-prd` |
| Validate a PR end-to-end | `archon-validate-pr` |
| Resolve merge conflicts | `archon-resolve-conflicts` |
| Just explore / debug / ask questions | `archon-assist` |

---

## 2.4 Isolation Commands

Archon uses git worktrees for isolation. Each workflow run gets its own worktree.

| Command | Description |
|---------|-------------|
| `archon isolation list` | List all active worktrees/environments |
| `archon isolation cleanup [days]` | Remove stale environments (default: 7 days) |
| `archon isolation cleanup --merged` | Remove environments with branches merged into main |

---

## 2.5 Continue / Complete Commands

| Command | Description |
|---------|-------------|
| `archon continue <branch> [msg]` | Continue work on an existing worktree with prior context |
| `archon continue <branch> --workflow <name>` | Continue with a specific workflow (default: `archon-assist`) |
| `archon continue <branch> --no-context` | Skip context injection |
| `archon complete <branch> [...]` | Complete branch lifecycle (remove worktree + branches) |

---

## 2.6 AI Provider Management

| Command | Description |
|---------|-------------|
| `archon ai key set <provider>` | Connect an API key (read from prompt/stdin) |
| `archon ai login <provider>` | Connect a subscription (claude/copilot) via OAuth |
| `archon ai list` | List connected AI provider keys |
| `archon ai logout <provider>` | Disconnect an AI provider key |
| `archon ai default <provider>` | Set default assistant |
| `archon ai tier set <tier> <provider> <model>` | Set a model tier (small/medium/large) |
| `archon ai tier list [--json]` | Show configured tiers vs defaults |
| `archon ai tier unset <tier>` | Reset tier to built-in default |
| `archon ai alias set <@name> <provider> <model>` | Set a @custom model alias |
| `archon ai alias list [--json]` | Show configured aliases |
| `archon ai alias unset <@name>` | Remove a custom alias |

Tier/alias commands support `--scope user|install` and optional `--effort <e>`.

---

## 2.7 Setup & Configuration

### Setup Commands

| Command | Description |
|---------|-------------|
| `archon setup` | Interactive setup wizard for credentials and config |
| `archon setup --spawn` | Open setup wizard in a new terminal window |
| `archon doctor` | Verify setup (binary path, auth, DB, adapters) |
| `archon auth github` | Connect GitHub identity via device flow |
| `archon serve` | Start web UI server (downloads on first run) |
| `archon serve --port <port>` | Custom port (default: 3090) |
| `archon skill install [path]` | Install bundled Archon skill into project |
| `archon telemetry status` | Show anonymous telemetry state |
| `archon telemetry reset` | Rotate anonymous install UUID |
| `archon validate workflows [name]` | Validate workflow definitions |
| `archon validate commands [name]` | Validate command files |

### Config File: `~/.archon/config.yaml`

```yaml
defaultAssistant: pi          # Default AI assistant (pi, opencode, etc.)
worktree:
  baseBranch: main            # Base branch for worktree creation
assistants:
  pi:
    enableExtensions: true
    claudeBinaryPath: /path/to/pi
    model: anthropic/claude-sonnet-4-20250514
  opencode:
    provider: openai
    apiKey: sk-...
    baseURL: https://...
    model: gpt-4o
```

### Wrapper Script: `~/.local/bin/archon`

Sets required env vars automatically:
- `CLAUDE_BIN_PATH` → Pi binary path
- `USER` and `ARCHON_USER_ID` → current username

---

## 2.8 Workflow Marketplace

| Command | Description |
|---------|-------------|
| `archon workflow search [query]` | Search available workflows |
| `archon workflow install <slug>` | Install a workflow (use `--force` to overwrite) |

---

## 2.9 Skill Installation

| Command | Description |
|---------|-------------|
| `archon skill install` | Install Archon skill into `.claude/skills/archon` (current dir) |
| `archon skill install /path/to/project` | Install into specific project |

---

## 2.10 Quick Start Examples

```bash
# Run a workflow (interactive)
archon workflow run archon-idea-to-pr "Add dark mode support"

# Run in background
archon workflow run archon-fix-github-issue "Fix #42" --detach

# Quick task without worktree
archon workflow run archon-assist --no-worktree "Explain this function"

# Run on a specific branch
archon workflow run archon-feature-development --branch feat/auth "Implement OAuth"

# Monitor progress
archon workflow status
archon workflow runs

# Continue from where a workflow left off
archon continue fix/issue-42 "The tests are still failing"

# Finish a branch
archon complete feat/dark-mode

# Check everything is working
archon doctor
```

---

## 2.11 Combined Pi + Archon Tips

| Tip | How |
|-----|-----|
| Use Pi as Archon's assistant | Set `defaultAssistant: pi` in `~/.archon/config.yaml` |
| Debug an Archon workflow | `archon workflow get <run-id> --json` |
| Run Archon with a specific Pi model | Set `model` under the `pi` assistant in config.yaml |
| Check Pi version for Archon compat | `pi --version` then `archon doctor` |
| Share a Pi session from Archon | Use `/share` inside Pi's interactive session |
| Export Archon workflow session | `pi --export <session-file> output.html` |
