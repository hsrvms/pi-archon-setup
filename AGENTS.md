# Project Instructions

## Archon Workflows

This project uses [Archon](https://github.com/coleam00/Archon) for deterministic AI coding workflows.

The Archon CLI is installed at `/usr/local/bin/archon`. Pi is configured as the default assistant.

### Environment

A wrapper script at `~/.local/bin/archon` sets the required env vars automatically:
- `CLAUDE_BIN_PATH` → Pi binary path
- `USER` and `ARCHON_USER_ID` → current username

Archon config is at `~/.archon/config.yaml` with `defaultAssistant: pi`.

Verify setup anytime with: `archon doctor`

### Running Archon Workflows

When asked to run an Archon workflow:

1. Run `archon workflow run <name> "<message>"` via bash to execute the workflow.
2. Use `--detach` to run in background: `archon workflow run <name> "<message>" --detach`
3. Use `--no-worktree` for quick tasks without git isolation.
4. Monitor progress with `archon workflow status`.
5. Check results with `archon workflow runs` or `archon workflow get <run-id>`.

### Available Workflows

| Workflow | When to use |
|----------|-------------|
| `archon-idea-to-pr` | End-to-end feature from idea to PR |
| `archon-piv-loop` | Plan-Implement-Validate with human-in-the-loop |
| `archon-fix-github-issue` | Fix or resolve a GitHub issue |
| `archon-feature-development` | Implement from an existing plan |
| `archon-plan-to-pr` | Execute an existing plan end-to-end |
| `archon-smart-pr-review` | Quick adaptive PR review |
| `archon-comprehensive-pr-review` | Full 5-agent PR review |
| `archon-refactor-safely` | Safe refactoring with behavior preservation |
| `archon-architect` | Architectural sweep and complexity reduction |
| `archon-adversarial-dev` | GAN-style adversarial development |
| `archon-assist` | General help, debugging, exploration (fallback) |
| `archon-create-issue` | Report a bug with auto-reproduction |
| `archon-resolve-conflicts` | Resolve merge conflicts on a PR |
| `archon-validate-pr` | Full E2E validation of a PR |
| `archon-interactive-prd` | Create a PRD through guided conversation |
| `archon-ralph-dag` | Ralph implementation loop from PRD |
| `archon-workflow-builder` | Create a new custom workflow |

### Workflow Isolation

Archon uses git worktrees for isolation. Each workflow run gets its own worktree so multiple tasks can run in parallel without conflicts.

- List active environments: `archon isolation list`
- Clean up stale environments: `archon isolation cleanup`
- Remove merged environments: `archon isolation cleanup --merged`
- Continue work on a branch: `archon continue <branch> "<message>"`
- Complete a branch lifecycle: `archon complete <branch>`

### Guidelines

- Always ask the user which workflow to run if the request is ambiguous.
- For feature ideas, prefer `archon-idea-to-pr` or `archon-piv-loop`.
- For bug fixes, prefer `archon-fix-github-issue`.
- For code review, prefer `archon-smart-pr-review` (quick) or `archon-comprehensive-pr-review` (thorough).
- When running workflows, use the `archon` CLI directly via bash.
- Check workflow status periodically and report progress to the user.

### Project Documentation

- `docs/PI-ARCHON-CHEATSHEET.md` — Comprehensive cheatsheet for Pi shortcuts, commands, CLI flags, and Archon workflows
- `docs/SETUP-GUIDE.md` — Step-by-step guide to reproduce this Pi + Archon setup in a devcontainer
