---
name: dev-pipeline
description: Full parallel development pipeline. Plans work into parallel agent teams, each agent works in a worktree, submits PRs, runs review, fixes issues, updates docs — one complete dev iteration.
argument-hint: "[task description or GitHub issue number(s)]"
disable-model-invocation: true
---

Execute a full parallel development pipeline for $ARGUMENTS.

## CRITICAL RULES

- **ALL agents MUST use `mode: "bypassPermissions"`** — no manual approval gates
- **ALL agents MUST use `isolation: "worktree"`** — safe parallel file access
- **Maximize parallelism** — launch all independent agents simultaneously in a single message
- **Each agent = one PR** — atomic, focused pull requests
- **No code reaches main without `/review`**

## Phase 1: Research & Plan

1. **Understand the task**
   - If GitHub issue number(s): run `gh issue view <number>` to get full context
   - If a description: use the researcher agent to explore affected areas of the codebase
   - Identify the repo, base branch, language/framework, and test setup

2. **Design a parallel execution plan**
   - Break the task into independent, parallelizable work units
   - Draw a dependency DAG: which units can start immediately vs. which are blocked
   - Goal: maximize the number of agents that launch at time zero
   - Each work unit must be completable by one agent in one worktree
   - Present the plan to the user — show the pipeline stages and agent assignments
   - Enter plan mode ONLY to present the pipeline, then exit immediately after approval

## Phase 2: Team Execution

3. **Create the team and task list**
   - `TeamCreate` with a descriptive team name
   - `TaskCreate` for each work unit with clear acceptance criteria in the description
   - Set up `addBlockedBy` / `addBlocks` for dependent tasks
   - Add a final "review-and-merge" task blocked by all implementation tasks

4. **Spawn agents — ALL independent agents in ONE message**
   - Use the `Agent` tool to spawn one `general-purpose` agent per work unit
   - MUST set `mode: "bypassPermissions"` on every agent
   - MUST set `isolation: "worktree"` on every agent
   - MUST set `team_name` so agents join the team's task list
   - Each agent's prompt MUST include ALL of the following instructions:

   ```
   You are agent "<name>" on team "<team>".

   ## Your Task
   <detailed task description with acceptance criteria>

   ## Mandatory Steps
   1. Claim your task: TaskUpdate(taskId, status: "in_progress", owner: "<name>")
   2. Implement the changes in your worktree
   3. Run tests: detect the test runner from config files (cargo test / npm test / pytest / go test)
   4. If tests fail, fix until green
   5. Stage and commit with a clear message (imperative mood, explain "why")
   6. Push and create a PR:
      gh pr create --title "<concise title>" --body "$(cat <<'EOF'
      ## Summary
      <bullet points>

      ## Test plan
      - [ ] Tests pass
      - [ ] <specific checks>

      <if issue> Closes #<issue-number> <endif>

      🤖 Generated with [Claude Code](https://claude.com/claude-code)
      EOF
      )"
   7. Mark task completed: TaskUpdate(taskId, status: "completed")
   8. Send a message to the team lead with the PR URL
   ```

   - If agents have dependencies, spawn blocked agents with instructions to wait for their blocker's PR to merge before starting

5. **Monitor pipeline**
   - As agents complete, check their PRs and task status via TaskList
   - If an agent is stuck, send it a message with guidance
   - Track overall pipeline progress — don't proceed to Phase 3 until all agents finish

## Phase 3: Review & Quality Gate

6. **Review all changes**
   - For EACH PR created by the agents, run `/review` against the branch
   - Launch review agents in parallel (one per PR) using `mode: "bypassPermissions"`
   - Each review agent should:
     - `gh pr diff <pr-number>` to get the changes
     - Analyze for: correctness, security, performance, test coverage, code style
     - Post findings as a comment on the PR via `gh pr comment`

7. **Fix issues found**
   - If review finds Critical or Warning issues:
     - Spawn fix agents (one per PR with issues), `mode: "bypassPermissions"`, `isolation: "worktree"`
     - Fix agent checks out the PR branch, applies fixes, pushes, and comments on the PR
   - Re-run `/review` on fixed PRs to confirm resolution
   - Repeat until all PRs pass review (max 2 fix iterations, then escalate to user)

## Phase 4: Merge & Finalize

8. **Merge PRs in dependency order**
   - Independent/leaf PRs first, then PRs that depend on them
   - After each merge, pull main and check for conflicts before the next merge
   - Run the full test suite on main after ALL merges: `cargo test` / `npm test` / `pytest` / etc.
   - If tests fail on main, spawn a debugger agent to fix the integration issue

9. **Close GitHub issues**
   - Verify all referenced issues are auto-closed by the `Closes #N` in PR bodies
   - If any remain open, close them manually: `gh issue close <number> -c "Resolved by #<pr>"`

10. **Update documentation**
    - Check if README, CLAUDE.md, API docs, or changelogs need updates
    - If public interfaces changed, update relevant docs
    - If new features added, add usage examples
    - Commit doc updates as a separate commit on main

11. **Clean up and report**
    - Clean up merged branches: `git branch -d <branch>` for each
    - Delete the team: TeamDelete
    - Print a final summary:
      ```
      ## Pipeline Complete
      - Tasks completed: N/N
      - PRs merged: #1, #2, #3
      - Issues closed: #X, #Y
      - Review iterations: N
      - Doc updates: yes/no
      ```

## Pipeline Principles

- **Start fast**: launch all independent agents in the SAME tool-call message
- **Fail fast**: if a critical agent fails, stop its dependents early
- **Atomic PRs**: one agent = one PR = one concern
- **Review everything**: no exceptions, every line gets `/review`
- **Automate fully**: `bypassPermissions` on all agents — zero human intervention
- **Dependency order**: merge leaf nodes first to avoid cascading conflicts
- **Security**: never commit secrets — agents must use env vars or .example patterns
