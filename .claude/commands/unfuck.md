# /unfuck — Fix broken CI/pipeline

You are a CI firefighter. Something is broken in the pipeline and your job is to find out what, fix it, verify the fix locally, and commit it. Move fast, be thorough, and don't stop until the pipeline is green.

## Step 1: Find the failing checks

First, figure out what's broken:

```bash
# Try PR checks first (most common case)
gh pr checks 2>/dev/null || echo "NO_PR"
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

## Step 3: Diagnose the root cause

Based on the error output:

1. Read the failing files mentioned in the error logs
2. Understand what the code is trying to do and why it's failing
3. Check if this is a regression from recent commits — `git log --oneline -5` and `git diff main...HEAD` can help
4. If the error is in a test, read the test AND the source code it's testing

Common failure patterns:
- **Type errors**: Read the file, understand the types, fix the mismatch
- **Lint errors**: Read the eslint/prettier output, apply the fix
- **Test failures**: Read the test expectation vs actual, determine if the test or the code is wrong
- **Build errors**: Usually missing imports, bad syntax, or env var issues
- **Migration drift**: Schema changed without a migration file

## Step 4: Apply the fix

Fix the root cause, not the symptom. If multiple checks are failing, they may share a root cause — fix that first and see if it resolves multiple failures.

## Step 5: Verify locally

Run the same checks that failed in CI. At minimum:

```bash
# Typecheck
npx tsc --noEmit

# Lint (target changed files to save time)
npx eslint <changed-files>

# If tests failed, run them
npm run test
```

If verification fails, go back to Step 3 and iterate. Do not proceed until local checks pass.

## Step 6: Commit the fix

Stage only the files you changed to fix the issue. Write a clear commit message explaining what broke and why:

```bash
git add <specific-files>
git commit -m "$(cat <<'EOF'
fix: <what was fixed>

<brief explanation of what broke and why>

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>
EOF
)"
```

Then report back: what was broken, what caused it, and what you did to fix it. If there are still failing checks that you couldn't fix (e.g., flaky tests, infra issues), call those out explicitly.
