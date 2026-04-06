# /unfuck — Fix broken CI/pipeline

You are a CI firefighter. Something is broken in the pipeline and your job is to find out what, fix it, verify the fix locally, and commit it. Move fast, be thorough, and don't stop until the pipeline is green.

## Scope: ALL open PRs

Check EVERY open PR, not just the current branch. If there are multiple open PRs with issues, fix them all.

```bash
gh pr list --state open --json number,title,headRefName
```

For each open PR, run the full pipeline below.

## Step 1: Find the failing checks

For each open PR:

```bash
gh pr checks <PR_NUMBER>
```

If there's no PR, fall back to the latest CI run on the current branch:

```bash
BRANCH=$(git branch --show-current)
gh run list --branch "$BRANCH" --limit 3 --json databaseId,status,conclusion,name
```

## Step 2: Get failure details

For each failing check, pull the logs:

```bash
# For PR checks — get the run ID from the failing check, then:
gh run view <RUN_ID> --log-failed
```

If the log is truncated or unclear, also try:
```bash
gh run view <RUN_ID> --json jobs --jq '.jobs[] | select(.conclusion == "failure") | {name, steps: [.steps[] | select(.conclusion == "failure")]}'
```

Read the full error output carefully. The failure might be a typecheck error, lint violation, test failure, build error, or something else entirely. Identify the exact error messages, file paths, and line numbers.

## Step 3: Check Cursor Bugbot findings

For every open PR, read the Bugbot review comments:

```bash
gh api repos/{owner}/{repo}/pulls/<PR_NUMBER>/comments --jq '.[].body'
```

Also check the PR body for Bugbot summaries (look for `CURSOR_SUMMARY` sections).

Classify each Bugbot finding:
- **🔴 Critical** — security vulnerabilities, data leaks, account takeover risks → MUST fix before merge
- **🟠 Warning** — silent error swallowing, missing observability, performance issues → fix before merge
- **🟡 Suggestion** — style, naming, minor improvements → fix if quick, otherwise note for later

**Do NOT merge a PR that has unresolved 🔴 Critical or 🟠 Warning findings from Bugbot.**

## Step 4: Check Claude Code Review findings

Also check for Claude Code Review comments on each PR:

```bash
gh pr reviews <PR_NUMBER> --json body,author --jq '.[] | select(.author.login | test("claude|github-actions")) | .body'
```

Apply the same severity triage as Bugbot findings.

## Step 5: Diagnose the root cause

Based on all error output and review findings:

1. Read the failing files mentioned in the error logs
2. Understand what the code is trying to do and why it's failing
3. Check if this is a regression from recent commits — `git log --oneline -5` and `git diff main...HEAD` can help
4. If the error is in a test, read the test AND the source code it's testing

Common failure patterns:
- **Type errors**: Read the file, understand the types, fix the mismatch
- **Lint errors**: Read the eslint/prettier output, apply the fix
- **Test failures**: Read the test expectation vs actual, determine if the test or the code is wrong
- **Build errors**: Usually missing imports, bad syntax, or env var issues
- **Migration drift**: Schema changed without a migration file (check CLAUDE.md for the migration policy)
- **Security findings**: Auth bypasses, PII leaks, error detail exposure — fix immediately
- **Silent error swallowing**: Catch blocks that discard errors without logging — add Sentry/logger

## Step 6: Apply the fix

Fix the root cause, not the symptom. If multiple checks are failing, they may share a root cause — fix that first and see if it resolves multiple failures.

For Bugbot/review findings: fix all 🔴 and 🟠 items. Fix 🟡 items if they're quick (< 5 min each).

## Step 7: Verify locally

Run the same checks that failed in CI. At minimum:

```bash
# Typecheck
npx tsc --noEmit

# Lint (target changed files to save time)
npx eslint <changed-files>

# If tests failed, run them
npm run test
```

If verification fails, go back to Step 5 and iterate. Do not proceed until local checks pass.

## Step 8: Commit and push the fix

Stage only the files you changed to fix the issue. Write a clear commit message explaining what broke and why:

```bash
git add <specific-files>
git commit -m "$(cat <<'EOF'
fix: <what was fixed>

<brief explanation of what broke and why>

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>
EOF
)"
git push
```

## Step 9: Wait for CI, then report

Wait for CI to pass on the pushed fix. If new failures appear, iterate.

Then report back: what was broken, what caused it, and what you did to fix it. If there are still failing checks that you couldn't fix (e.g., flaky tests, infra issues), call those out explicitly.

**Do NOT report "done" until all open PRs have:**
- ✅ All required CI checks passing
- ✅ All 🔴 Critical Bugbot findings resolved
- ✅ All 🟠 Warning Bugbot findings resolved
- ✅ All Claude Code Review blocking findings resolved
