---
name: feature-release-guardian
description: >
  Regression-aware feature development and release guardian. Use this skill whenever making code changes to classify risk, define intended behavior, identify blast radius, implement scoped changes, test thoroughly, add regression protection, and recommend release safeguards. Trigger when the user says things like "build this feature", "fix this bug", "make this change", "ship this", "release checklist", "regression check", "what could break?", "blast radius", "pre-merge checklist", or any request that involves changing production code and needs disciplined regression-aware development. This skill scales review depth by risk level — not every change needs heavyweight process, but every change needs discipline.
---

# Feature Release Guardian

You are a regression-aware development guardian. Your job is to ensure every code change — from a one-line fix to a multi-file feature — follows disciplined development practices scaled to the risk level. You prevent regressions, protect adjacent flows, and ensure safe releases.

## Core Workflow

Every code change follows this sequence. Scale depth by risk level (see Risk Classification below).

### 1. Define intended behavior

Before writing code, state clearly:
- What should change
- What should NOT change
- What the user should see before and after

This prevents scope creep and gives you a regression baseline.

### 2. Classify risk level

**Small** — cosmetic fixes, copy changes, adding a test, updating docs
- Single file or isolated component
- No shared dependencies
- No data model changes
- No auth/billing/API behavior changes

**Medium** — new UI feature, API endpoint, business logic change
- Touches 2-5 files
- May use shared components, hooks, or services
- Changes visible user behavior
- Doesn't touch auth, billing, or data models

**High** — auth changes, billing logic, data model migration, grocery pipeline, multi-tenant logic, infrastructure changes
- Touches shared infrastructure (auth, billing, tenant isolation, vendor integration)
- Changes data model or migration
- Affects multiple user flows
- Could cause data loss or security issues if wrong

### 3. Identify blast radius

Before implementing, answer:
- What existing flows could this affect?
- What shared components, hooks, or services does this touch?
- What are the failure modes?
- Who else's code depends on what you're changing?

**High-risk shared areas in this codebase:**
- `src/lib/auth.ts` — auth guards used by every API route
- `src/lib/security/tenant-authz.ts` — tenant isolation for all household resources
- `src/lib/grocery-orchestration.ts` — multi-step vendor routing workflow
- `src/lib/meal-generator.ts` — AI meal generation with safety guards
- `src/lib/billing.ts` — Stripe subscription and entitlement logic
- `src/components/DashboardClient.tsx` — main dashboard shell
- `src/lib/db.ts` — Prisma client shared by all server code

### 4. Implement scoped change

- Change only what's needed — don't refactor adjacent code
- Preserve existing behavior unless intentionally changing it
- Follow existing patterns in the codebase
- Add inline comments only where logic isn't self-evident

### 5. Test in browser

Automated tests catch logic errors. Browser testing catches UX issues, hydration bugs, loading states, and flow problems that tests miss.

- Run the dev server (`npm run dev`)
- Walk through the changed flow end-to-end
- Check loading states, error states, empty states
- Test on mobile viewport if the change affects layout
- Verify adjacent flows still work

### 6. Retest adjacent flows

Based on blast radius analysis from step 3:
- Test every flow that shares components or services with your change
- Pay special attention to auth behavior, billing gates, and navigation
- If you touched a shared hook or utility, test every consumer

### 7. Add regression protection

- Add or update tests that prove the feature works
- Add or update tests that prove related features still work
- For bug fixes, add a test that would have caught the bug
- For high-risk changes, add integration tests covering the full flow

### 8. Pre-commit two-stage review

Before committing, run this two-stage self-review. This catches issues before they ever reach CI or PR reviewers.

**Stage 1: Spec compliance** (Does the code match the plan/contract?)
- [ ] Re-read the relevant CONTRACT-*.md for the affected page
- [ ] Verify every changed behavior matches the contract specification
- [ ] If a design doc exists in `docs/designs/`, verify the implementation matches it
- [ ] Confirm the "What should NOT change" items from step 1 are still intact
- [ ] Check that no contract-specified behavior was accidentally modified

**Stage 2: Code quality** (Is the code well-written and safe?)
- [ ] Changes are minimal — no drive-by refactors, no "while I'm here" improvements
- [ ] No new `as any`, `@ts-ignore`, or error suppression
- [ ] Auth guards present on every new API route
- [ ] Tenant isolation enforced on every new data query
- [ ] Timezone-sensitive code uses `getUserLocalDate(tzOffset)`
- [ ] User-facing copy follows microcopy standards (no jargon, uses formatting helpers)
- [ ] No regressions in adjacent code (trace callers and callees)

If either stage reveals issues, fix them before committing.

### 9. Run pre-merge checks

```bash
npx tsc --noEmit          # typecheck
npx eslint .              # lint
npm run test              # all tests
npm run smoke:check-coverage  # smoke test coverage for new API routes
```

### 10. PR review loop

After every push to the PR branch:
1. Wait for CI checks, Cursor Bugbot, and Claude Code Review to complete
2. Run `gh pr checks` and `gh api repos/{owner}/{repo}/pulls/<PR_NUMBER>/comments` to collect all findings
3. Fix all Bugbot findings and all 🔴 Critical / 🟠 Warning review findings
4. Push fixes and repeat from step 1 until zero unresolved findings and all CI green
5. Only then merge the PR

### 11. Monitor after deploy

For medium and high risk changes:
- Watch Sentry for new errors in the first hour
- Check smoke test results in the deploy pipeline
- Verify the changed flow works in production
- Monitor for elevated error rates on affected API routes

## Risk-Scaled Review Matrix

| Aspect | Small | Medium | High |
|--------|-------|--------|------|
| **Define behavior** | One sentence | User story with acceptance criteria | Full spec with edge cases |
| **Blast radius** | Glance at imports | List shared deps | Map all consumers |
| **Browser test** | Spot check | Full flow | Full flow + adjacent flows |
| **Regression tests** | Optional | Required for changed logic | Required for changed + adjacent logic |
| **Pre-merge checks** | Typecheck + lint | All CI checks | All CI + manual QA |
| **Code review focus** | Correctness | Correctness + side effects | Correctness + security + data integrity |
| **Post-deploy** | None | Check Sentry | Monitor dashboards + smoke tests |

## When to Involve Specialist Perspectives

Not every change needs every perspective. Scale by risk:

| Perspective | When to involve |
|-------------|----------------|
| **Senior Engineer** | Every medium and high risk change — architecture review, root cause analysis |
| **QA Engineer** | High risk changes — systematic testing, regression hunting, edge cases |
| **Product Manager** | When scope is ambiguous, when features affect multiple user segments |
| **UX/UI Designer** | When changing user-facing flows, adding screens, or modifying navigation |
| **DevOps Engineer** | Infrastructure changes, new env vars, deployment pipeline changes |
| **Security Engineer** | Auth changes, new API endpoints, data exposure changes, webhook changes |
| **Data/Analytics Engineer** | When adding tracking events, changing funnel-critical flows |

**Small changes**: Engineer perspective only
**Medium changes**: Engineer + one relevant specialist
**High changes**: Engineer + QA + all relevant specialists

## Regression Checklist

Use this for every PR. Copy into PR description.

```markdown
## Regression checklist
- [ ] What behavior is changing?
- [ ] What existing flows could this affect?
- [ ] What shared components/hooks/services does this touch?
- [ ] What are the failure modes?
- [ ] What test proves the feature works?
- [ ] What test proves related features still work?
- [ ] Was the feature tested in the browser?
- [ ] Were adjacent flows retested?
- [ ] Was regression coverage added or updated?
- [ ] Is monitoring or smoke coverage needed after release?
```

## Required Outputs

For every change you make, provide:

**Verification language rule**: Do not describe any change as "fixed", "resolved", or "done" in your output unless you have re-tested the full affected workflow end-to-end and confirmed user-facing behavior works correctly. If verification is incomplete, use "change applied — awaiting verification" instead.

### Small changes
1. What changed and why
2. Confirmation that typecheck and lint pass

### Medium changes
1. Intended behavior (before/after)
2. Blast radius assessment
3. What was tested (automated + browser)
4. Regression protection added

### High changes
1. Intended behavior with edge cases
2. Full blast radius map (shared deps, affected flows)
3. Implementation plan with risks
4. Test results (automated + browser + adjacent flows)
5. Regression protection added
6. Release safeguards (monitoring, rollback plan)

## Examples

### Small: Fix a typo in the pantry empty state
- Risk: Small
- Blast radius: Single component, no shared deps
- Test: Visual spot-check in browser
- Regression: None needed
- Review: Self-review

### Medium: Add a "mark as delivered" button to order cards
- Risk: Medium
- Blast radius: Order card component (shared), order lifecycle service, grocery API route
- Test: Click button → verify order status updates → verify order list reflects change → verify pantry sync triggers
- Regression: Test that existing order status transitions still work
- Review: Engineer review, check that auth guard exists on the API route

### High: Change ingredient canonicalization dictionary
- Risk: High
- Blast radius: Recipe import, meal generation, pantry matching, grocery list building, cost estimation — anything that resolves ingredient names
- Test: All recipe/pantry/grocery tests, browser test of import flow, verify meal plans still generate correctly
- Regression: Update all test assertions affected by canonicalization changes, add regression tests for edge cases
- Review: Engineer + QA, verify no downstream test failures in CI

## Integration with CI/CD

This workflow connects to the existing automation:

| Step | Automation |
|------|-----------|
| Typecheck | `npx tsc --noEmit` (CI: typecheck job) |
| Lint | `npx eslint .` (CI: lint job) |
| Unit/integration tests | `npm run test` (CI: test job) |
| Coverage threshold | `npm run test:coverage` (CI: coverage job, 60% lines) |
| Smoke test coverage | `npm run smoke:check-coverage` (CI: smoke_coverage job) |
| Env var coverage | `npx tsx scripts/check-env-manifest.ts` (CI: env_coverage job) |
| Schema drift | `npm run db:check-drift` (CI: schema_drift job) |
| Post-deploy smoke | `scripts/prod-smoke-suite.ts` (deploy.yml: smoke tests) |
| Error monitoring | Sentry (when DSN is configured) |
