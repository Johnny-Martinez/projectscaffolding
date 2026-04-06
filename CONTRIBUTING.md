# Contributing to {{PROJECT_NAME}}

## Quick Start

```bash
cp .env.example .env
{{PACKAGE_MANAGER}} install
{{PACKAGE_MANAGER}} run db:push
{{PACKAGE_MANAGER}} run db:seed
{{PACKAGE_MANAGER}} run dev                    # http://localhost:{{DEV_SERVER_PORT}}
```

## Development Workflow

Every change follows this process — scaled by risk:

1. **Define intended behavior** — what changes, what doesn't
2. **Classify risk** — small / medium / high ([details](docs/feature-release-playbook.md))
3. **Design doc** (medium/high risk) — produce a spec in `docs/designs/` before writing code. See `.claude/skills/design-doc/SKILL.md`
4. **Identify blast radius** — shared components, hooks, services affected
5. **Write tests first** — RED-GREEN-REFACTOR cycle for new code. See `.claude/skills/test-driven-development/SKILL.md`
6. **Implement** — scoped changes, existing patterns
7. **Pre-commit review** — spec compliance then code quality
8. **Test in browser** — full flow, not just the changed screen
9. **Retest adjacent flows** — anything sharing dependencies
10. **Run pre-merge checks** — see below
11. **Monitor after deploy** — observability, smoke tests

## Pre-Merge Checks

Run before every PR:

```bash
{{TYPECHECK_COMMAND}}                          # typecheck
{{LINT_COMMAND}}                                # lint
{{TEST_COMMAND}}                                # all tests
```

## Code Review Standards

See [REVIEW.md](REVIEW.md) for the full checklist. Key points:

- Every API route needs an auth guard (`{{AUTH_GUARD_FUNCTION}}`, `{{ADMIN_GUARD_FUNCTION}}`, or `{{AUTH_USER_FUNCTION}}`)
- All data queries must filter by tenant ID (tenant isolation)
- Expensive operations need rate limiting
- Use Zod schemas for input validation, Prisma for parameterized DB access
- Keep route handlers thin — delegate logic to `src/lib/` modules

## New Feature Checklist

Before marking any feature complete (from [CLAUDE.md](CLAUDE.md)):

1. **Database migration** — if schema changed, run `npx prisma migrate dev --name <description>`
2. **Infrastructure as Code** — new AWS resources go in `infra/terraform/`
3. **Route protection** — auth guard on every new API route
4. **Environment variables** — update `{{ENV_VALIDATION_PATH}}`, `.env.example`, Terraform, Dockerfile
5. **CI test coverage** — new tests wired into `.github/workflows/ci.yml`
6. **Smoke test coverage** — new API routes get smoke tests in `{{SMOKE_TESTS_SCRIPT}}`

## PR Template

PRs use the template at `.github/pull_request_template.md` which includes:
- Risk level classification
- Regression checklist (10 items)
- Pre-merge checks

## Branch Conventions

- `main` — production branch, deploys automatically
- `fix/*` — bug fixes
- `feat/*` — new features
- `chore/*` — infrastructure, tooling, docs

## Testing

| Type | Location | Run |
|------|----------|-----|
| Unit tests | `src/lib/*.test.ts` | `{{TEST_COMMAND}}` |
| Integration tests | `tests/*.test.ts` | `{{TEST_COMMAND}}` |
| Smoke tests | `{{SMOKE_TESTS_SCRIPT}}` | `{{PACKAGE_MANAGER}} run smoke:prod` |

## AI-Assisted Development

This repo includes AI specialist skills in `.claude/skills/` for use with Claude Code:
- `feature-release-guardian` — regression-aware development workflow
- `qa-engineer`, `senior-engineer`, `product-manager`, `ux-designer`, `devops-engineer`, `security-engineer` — specialist perspectives
