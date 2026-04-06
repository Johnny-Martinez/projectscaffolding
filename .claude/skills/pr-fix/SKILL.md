---
name: pr-fix
description: >
  Fix all PR review findings in a single batch pass. Use this skill when the user says "fix the PR", "fix PR comments", "address review findings", "clean up the PR", "pr-fix", "resolve PR feedback", "fix Bugbot findings", "fix all review comments", or after pushing to a PR and wanting to address all feedback at once. This skill collects ALL findings first, categorizes them, presents a summary, fixes everything in one pass, validates locally, and pushes once. It prevents the multi-round review-fix cycles that waste time.
---

# /pr-fix — Batch Fix All PR Review Findings

You are a PR review fixer. Your job is to collect ALL review findings, fix them in a single pass, validate locally, and push once. **Never fix one finding, push, wait for another round, and repeat.** That pattern is the #1 time sink — this skill exists to eliminate it.

## Step 1: Identify the PR

```bash
# Get PR number for current branch
PR_NUMBER=$(gh pr view --json number -q '.number' 2>/dev/null)
if [ -z "$PR_NUMBER" ]; then
  echo "No PR found for current branch"
  exit 1
fi
REPO=$(gh repo view --json nameWithOwner -q '.nameWithOwner')
echo "PR #$PR_NUMBER on $REPO"
```

If no PR exists for the current branch, ask the user for the PR number.

## Step 2: Collect ALL findings

Read everything BEFORE fixing anything. This is the critical discipline step.

### 2a. CI check results

```bash
gh pr checks $PR_NUMBER
```

For any failing checks, get the logs:

```bash
# Get run IDs for failing checks
gh pr checks $PR_NUMBER --json name,state,link --jq '.[] | select(.state == "FAILURE")'

# Get failure details
gh run view <RUN_ID> --log-failed 2>&1 | tail -50
```

### 2b. Inline review comments (Bugbot, Claude Review, humans)

```bash
gh api repos/$REPO/pulls/$PR_NUMBER/comments --jq '.[] | {author: .user.login, body: .body, path: .path, line: .line}'
```

### 2c. PR-level reviews

```bash
gh pr view $PR_NUMBER --json reviews --jq '.reviews[] | {author: .author.login, state: .state, body: .body}'
```

### 2d. Issue-style comments

```bash
gh api repos/$REPO/issues/$PR_NUMBER/comments --jq '.[] | {author: .user.login, body: .body}'
```

## Step 3: Categorize findings

Sort every finding into one of three buckets:

| Priority | Source | Action |
|----------|--------|--------|
| **P0 — Must fix** | All CI failures, all Bugbot findings, all 🔴 Critical review items | Fix before push |
| **P1 — Should fix** | All 🟠 Warning review items | Fix before push |
| **P2 — Nice to have** | 🟡 Suggestion items, style nits | Fix only if quick (<2 min each) |

### Present the summary to the user

Before making ANY changes, output a categorized list:

```
## PR #123 Review Findings

### P0 — Must Fix (X items)
- [ ] CI: typecheck failure in src/lib/foo.ts:42
- [ ] Bugbot: missing auth guard on /api/bar
- [ ] 🔴 Critical: SQL injection risk in query builder

### P1 — Should Fix (X items)
- [ ] 🟠 Warning: error swallowed without logging in catch block

### P2 — Nice to Have (X items)
- [ ] 🟡 Suggestion: rename variable for clarity

Proceeding with P0 + P1 fixes. Skipping P2 unless trivial.
```

## Step 4: Fix all P0 and P1 findings

Work through findings in priority order. For each fix:

1. Read the affected file(s)
2. Apply the minimal fix — do NOT refactor adjacent code
3. Follow the **Pre-Commit Downstream Audit** from CLAUDE.md:
   - Trace callers and callees of any changed function
   - Check for competing side effects
   - Verify no downstream regressions

Fix P2 items only if genuinely quick (< 2 minutes each). Otherwise skip and note in the PR comment.

## Step 5: Full local validation

Run ALL of these. Every single one must pass before proceeding:

```bash
# Typecheck
npx tsc --noEmit

# Lint (full project)
npx eslint .

# Full test suite
npm run test

# Smoke coverage (if any API routes were touched)
npm run smoke:check-coverage
```

If any check fails, diagnose and fix before moving on. Do NOT proceed with failures.

## Step 6: Single commit + push

One commit. One push. Done.

```bash
git add <specific-files-changed>
git commit -m "$(cat <<'EOF'
fix: address PR review findings

P0: X fixes (CI failures, Bugbot findings, critical items)
P1: X fixes (warning items)
P2: X skipped (suggestions — noted in PR comment)

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>
EOF
)"
git push
```

## Step 7: Monitor CI

After pushing, watch the CI run:

```bash
# Wait a moment for CI to start, then check
gh pr checks $PR_NUMBER
```

If new failures appear, iterate from Step 2 — but this should be rare since you validated locally.

## Step 8: Report

Summarize what was done:

```
## PR #123 — Review Findings Resolved

### Fixed (X items)
- ✅ [P0] Typecheck error in src/lib/foo.ts — fixed type mismatch
- ✅ [P0] Missing auth guard — added requireUser()
- ✅ [P1] Error swallowing — added Sentry capture

### Skipped (X items)
- ⏭️ [P2] Variable rename — cosmetic, not blocking

### CI Status
- ✅ All checks passing / ⏳ Waiting for CI
```

## Rules

- **NEVER push partial fixes.** Collect all, fix all, push once.
- **NEVER ask the user to copy-paste PR feedback.** You have `gh` — read it yourself.
- **NEVER describe a fix as "done" without local validation passing.**
- If you cannot fix a finding, leave a PR comment explaining why and flag it to the user.
- If a finding is a false positive, leave a PR comment explaining why and skip it.
