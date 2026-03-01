# /dev-pipeline

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill that turns a task description (or GitHub issues) into a fully automated parallel development pipeline.

One slash command. Multiple agents. Atomic PRs. Automated review. Zero manual gates.

## What it does

```
/dev-pipeline Add WebSocket support with real-time dashboard
```

```
Phase 1: Research & Plan
  └─ Explore codebase, break task into parallel work units, present DAG

Phase 2: Team Execution (parallel)
  ├─ Agent 1 → worktree → implement → test → PR #101
  ├─ Agent 2 → worktree → implement → test → PR #102
  ├─ Agent 3 → worktree → implement → test → PR #103
  └─ Agent 4 (blocked by 1) → waits → implement → test → PR #104

Phase 3: Review & Quality Gate
  ├─ /review on each PR (parallel)
  ├─ Fix agents for any issues found
  └─ Re-review until clean

Phase 4: Merge & Finalize
  ├─ Merge PRs in dependency order
  ├─ Full test suite on main
  ├─ Close referenced GitHub issues
  ├─ Update docs
  └─ Print summary
```

**Only one human touchpoint**: approving the plan in Phase 1. Everything after runs autonomously.

## Install

```bash
git clone https://github.com/anescaper/claude-dev-pipeline.git
cd claude-dev-pipeline
./install.sh
```

This copies the skill to `~/.claude/skills/dev-pipeline/SKILL.md`.

## Uninstall

```bash
./uninstall.sh
```

## Usage

In any Claude Code session:

```
# From a task description
/dev-pipeline Add user authentication with JWT, rate limiting, and audit logging

# From GitHub issues
/dev-pipeline #42 #43 #44

# From a broad goal
/dev-pipeline Refactor the signal processing engine into separate crates
```

## How it works

| Concept            | Implementation                                                           |
| ------------------ | ------------------------------------------------------------------------ |
| **Parallelism**    | All independent agents launch simultaneously in one tool-call message    |
| **Isolation**      | Every agent works in a git worktree — no file conflicts                  |
| **Permissions**    | `bypassPermissions` on all agents — fully automated, no approval prompts |
| **Atomic PRs**     | One agent = one PR = one concern                                         |
| **Review gate**    | Every PR gets `/review` before merge — no exceptions                     |
| **Fix loop**       | Review issues trigger fix agents, max 2 iterations before escalating     |
| **Merge order**    | Dependency-aware — leaf PRs first to avoid cascading conflicts           |
| **Issue tracking** | `Closes #N` in PR bodies auto-closes referenced GitHub issues            |
| **Docs**           | Documentation updates committed separately after all merges              |

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI installed
- `gh` CLI authenticated (`gh auth login`)
- Git configured with push access to your repos

## Design philosophy

This skill encodes a development methodology:

1. **Plan once, execute in parallel** — break work into independent units, maximize concurrency
2. **Every change gets reviewed** — automated code review catches issues before merge
3. **Fix forward** — review findings spawn fix agents instead of blocking the pipeline
4. **Atomic contributions** — each agent produces a focused, reviewable PR
5. **Dependency-aware merging** — merge order prevents integration conflicts

Built for codebases that use GitHub PRs and issues as the source of truth.

## License

MIT
