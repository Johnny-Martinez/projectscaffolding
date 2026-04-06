# {{PROJECT_NAME}}

## Permissions

- Claude always has permission to read, write, and modify files in this project directory without asking first.

## Critical Rules

- **AWS CLI**: Every command MUST use `--profile {{AWS_PROFILE}}`. Our account is {{AWS_ACCOUNT_ID}}.
- **Contracts first**: Before modifying any page or API route, read `contracts/CONTRACT-*.md` + `contracts/CROSS-CUTTING.md`.
- **"Fixed" means verified**: Never say "fixed" unless the full workflow was re-tested end-to-end. Say "change applied — awaiting verification" if unverified.
- **One fix per commit**: No omnibus commits. Reference the issue number. No drive-by refactors.
- **3-file rule**: If a fix touches 3+ files, trace every caller/callee for downstream regressions before committing.
- **Timezone**: Never use `new Date()` server-side without `{{TIMEZONE_HELPER}}`. See `contracts/CROSS-CUTTING.md`.
- **No internal jargon in UI**: Developer internals are not user copy. See `contracts/CROSS-CUTTING.md` for formatting helpers.

## Git & Worktrees

1. **Verify context**: `git rev-parse --show-toplevel` + `git branch --show-current`
2. **Copy `.env`**: `cp <main-repo>/.env <worktree>/.env` + `{{PACKAGE_MANAGER}} install`
3. **Port {{DEV_SERVER_PORT}} is shared**: Kill the main repo dev server before starting in a worktree
4. **Full worktree reference**: `.claude/ENVIRONMENTS.md`

## Overview

{{PROJECT_DESCRIPTION}}

## Tech Stack

- **Framework**: {{FRAMEWORK}}, {{LANGUAGE}}
- **Database**: {{DATABASE}}
- **Auth**: {{AUTH_SYSTEM}}
- **Payments**: {{PAYMENT_SYSTEM}}
- **Infra**: {{DEPLOY_TARGET}}, Terraform IaC, Docker
- **Observability**: {{OBSERVABILITY}} | **Email**: {{EMAIL_SERVICE}} | **Package Manager**: {{PACKAGE_MANAGER}}

## Project Structure

```
src/app/           # App Router (pages + API routes)
src/components/    # React components
src/lib/           # Business logic, utilities, integrations
contracts/         # Written specs for every page/route — READ THESE FIRST
docs/playbooks/    # Operational runbooks — see docs/playbooks/README.md
docs/adr/          # Architecture Decision Records — settled, do not relitigate
prisma/            # Schema, migrations, seed
infra/terraform/   # IaC modules
scripts/           # Deployment, automation
tests/             # Domain-organized tests
```

## Key Conventions

### Auth Guards (every API route, no exceptions)

- `{{AUTH_GUARD_FUNCTION}}` — throws 401 | `{{ADMIN_GUARD_FUNCTION}}` — admin + MFA
- `{{AUTH_USER_FUNCTION}}` — returns user or null
- Dashboard pages: `requireUserForPage()` or layout guard

### Tenant Isolation (`{{SECURITY_MODULE_PATH}}`)

- `{{TENANT_AUTHZ_FUNCTION}}` / `{{TENANT_RESOURCE_FUNCTION}}` / `{{TENANT_SCOPE_FUNCTION}}`
- Denied access → audit-logged, returns 404 (obscured) or 403

### Infrastructure as Code

All infra changes through Terraform in `infra/terraform/`. Never provision resources manually.

## Plan Task Discipline

When creating implementation plans (plan mode, TodoWrite, or design docs), every task must meet these standards:

- **2-5 minute tasks.** Break work into tasks that take 2-5 minutes each. If a task would take 30 minutes, it's actually 6+ tasks. Decompose further.
- **Exact file paths.** Every task must name the specific files to create or modify.
- **Verification step per task.** Every task must include how to verify it works (run a test, check in browser, confirm typecheck passes).
- **No placeholders.** Reject tasks containing TBD, "figure out later", "something similar to", or vague descriptions.
- **Complete context.** Each task should be self-contained enough that a fresh agent could execute it without reading the conversation history.

## UI Verification Gate

After changing files under `src/app/`, `src/components/`, or `src/features/`:

1. `preview_start("next-dev")` → navigate to affected page
2. `preview_console_logs` — zero errors
3. `preview_snapshot` — verify content
4. `preview_screenshot` — share with user

Do NOT commit UI changes without visual verification.

## Pre-Commit Audit

Before every commit, trace every changed function through its full call chain:

1. **Follow callers**: Changed a signature/prop? Verify every call site.
2. **Follow callees**: Changed what a function calls? Verify downstream handling.
3. **Competing side effects**: Adding `router.push`, `setState`, `setTimeout`? Verify nothing else in the same flow does it.
4. **Render-phase purity**: No `setState`/`setTimeout` in render body — use `useEffect`.

## PR Review Loop

After every `git push`, proactively check CI + reviews:

```bash
gh pr checks <PR_NUMBER>
gh api repos/{owner}/{repo}/pulls/<PR_NUMBER>/comments --jq '.[] | {author: .user.login, body: .body, path: .path}'
gh pr view <PR_NUMBER> --json reviews,comments
```

- Bugbot findings + Claude Critical/Warning: must fix before merge
- Fix, push, repeat until clean. Never ask the user to relay PR feedback.

## New Feature Checklist

Before marking any feature complete — skipping any item has caused outages:

1. **Migration**: Schema change → `npx prisma migrate dev --name <desc>` (pre-commit hook blocks missing migrations)
2. **IaC**: New AWS resources → update `infra/terraform/` modules + `envs/prod` wiring
3. **Route protection**: API routes need auth guards, dashboard pages need `requireUserForPage()`
4. **Env vars**: Update ALL of: `{{ENV_VALIDATION_PATH}}`, `{{ENV_MANIFEST_SCRIPT}}`, `.env.example`, Terraform, Dockerfile if `NEXT_PUBLIC_*`.
5. **CI coverage**: New test file → wire into `.github/workflows/ci.yml` change-detection filters
6. **Smoke tests**: New API route → add to `{{SMOKE_TESTS_SCRIPT}}`
7. **Post-deploy verify**: First deploy → manually verify happy path in production
8. **CHANGELOG**: Update `CHANGELOG.md` for every user-facing change

## Commands

```bash
{{PACKAGE_MANAGER}} run dev              # Dev server (port {{DEV_SERVER_PORT}})
{{PACKAGE_MANAGER}} run build            # Production build
{{PACKAGE_MANAGER}} run test             # All tests
{{TYPECHECK_COMMAND}}                     # Typecheck
{{LINT_COMMAND}}                          # Lint
```

## Contract-Driven Development

Before modifying any page or API route:

1. Find the contract: `contracts/README.md` has the route-to-contract mapping
2. Read the full contract — it is the specification
3. Read `contracts/CROSS-CUTTING.md` — timezone, auth, copy rules apply everywhere
4. Check the Testing Checklist in the contract before opening a PR

Contracts are the source of truth. If code and contract disagree, the contract wins.

## Reference Documents

| What | Where |
|------|-------|
| Contract index (route map) | `contracts/README.md` |
| Page/route specs | `contracts/CONTRACT-*.md` |
| Cross-cutting rules (timezone, copy, auth) | `contracts/CROSS-CUTTING.md` |
| Agent rules (all AI coding tools) | `AGENTS.md` |
| Environment details, secrets, deploy | `.claude/ENVIRONMENTS.md` |
| Architecture decisions | `docs/adr/` |
| Operational playbooks | `docs/playbooks/` (see `README.md` index) |
| Design system | `docs/reference/design-system.md` |
| Known problem areas | `docs/reference/known-issues.md` |
| Smoke testing details | `docs/reference/smoke-testing.md` |
| PR description template | `PR_DESCRIPTION.md` |
| PR GitHub template | `.github/pull_request_template.md` |
