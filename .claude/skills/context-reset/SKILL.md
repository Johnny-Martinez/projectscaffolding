---
name: context-reset
description: >
  Save or resume work session state. Use when the user says "/context-reset",
  "save session", "bookmark this", "snapshot state", or when they say
  "/context-resume", "pick up where we left off", "load session", "what was I
  working on?".
---

# Context Reset / Resume

## /context-reset — Save session bookmark

When the user wants to save their current session state:

1. Gather git state:
   ```bash
   git branch --show-current
   git rev-parse --show-toplevel
   git status --short
   git log --oneline -5
   git diff --stat
   ```

2. From the conversation, synthesize:
   - What was the goal of this session
   - What's been completed
   - What remains to be done
   - Key decisions made (and why)
   - Gotchas or non-obvious context that would be expensive to re-derive
   - Important files touched or discovered

3. Write to `.claude/sessions/<YYYY-MM-DD-HHMMSS>.md` using this template:

   ```markdown
   # Session: <one-line summary>
   **Saved**: <timestamp>
   **Branch**: `<branch>`
   **Worktree**: `<path>`

   ## Goal
   <What we were trying to accomplish>

   ## Done
   - <completed item>

   ## Remaining
   - <todo item>

   ## Key Decisions
   - <decision and rationale>

   ## Gotchas
   - <non-obvious context that would be expensive to re-derive>

   ## Key Files
   - `path/to/file` — <why it matters>
   ```

4. Keep it concise. The snapshot should be under 60 lines. If you need more,
   you're including too much detail — let git be the source of truth for diffs.

5. Confirm: "Session saved to `.claude/sessions/<filename>.md`"

## /context-resume — Load the latest session

When the user wants to resume a previous session:

1. Find the latest snapshot:
   ```bash
   ls -1 .claude/sessions/*.md | sort | tail -1
   ```

2. Read it and orient yourself:
   - Check that the branch still exists and check it out if needed
   - Run `git status` and `git log --oneline -3` to see what changed since the snapshot
   - Compare current state against the snapshot's "Remaining" list

3. Present a brief summary:
   > **Resuming session**: <summary>
   > **Branch**: `<branch>` | **Status**: <clean/dirty>
   > **Remaining work**: <bullet list>
   > **Key context**: <gotchas to keep in mind>

4. Ask: "Ready to continue? What should we pick up first?"

If the user wants a specific (non-latest) session, `ls .claude/sessions/` and
let them pick.
