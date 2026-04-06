# AGENTS.md

> Rules for all AI coding agents (Cursor, Claude Code, Copilot). For the full project guide, see `CLAUDE.md`.

## Quick Start

| Service | Command | Port |
|---------|---------|------|
| Dev server | `{{PACKAGE_MANAGER}} run dev` | {{DEV_SERVER_PORT}} |
| Background worker | `{{BACKGROUND_WORKER_COMMAND}}` | n/a |

- **Install**: `{{PACKAGE_MANAGER}} install`
- **DB setup**: `scripts/start.sh` handles install, DB push, seed
- **Health check**: `GET /api/health` returns `{"status":"ok"}` with DB latency

## Agent Rules

These apply to ALL agents. Most are enforced by `CLAUDE.md` — this is the abbreviated version.

1. **Contracts first** — read `contracts/CONTRACT-*.md` + `contracts/CROSS-CUTTING.md` before modifying any route or page.
2. **No `new Date()` server-side** without `{{TIMEZONE_HELPER}}` from `{{TIMEZONE_MODULE_PATH}}`.
3. **One concern per commit** — no bundled changes. Bug fixes under 50 lines.
4. **Read before write** — check `src/lib/` for existing utilities before creating new ones.
5. **"Fixed" = verified** — never claim fixed without end-to-end re-test of the affected workflow.
6. **PR review loop** — after every push, check `gh pr checks` + review comments. Fix all blocking findings. Repeat until clean.
7. **Schema changes need migrations** — `npx prisma migrate dev`, not just `db push`. Pre-commit hook enforces this.
8. **Test-first for new code** — write a failing test before production code (RED-GREEN-REFACTOR). See `.claude/skills/test-driven-development/SKILL.md`.
9. **Design doc for medium/high risk** — produce a spec in `docs/designs/` with Error & Rescue Registry and Shadow Path Tracing before coding. See `.claude/skills/design-doc/SKILL.md`.
10. **4-phase debugging** — root cause investigation → pattern analysis → hypothesis testing → fix & verification. No guessing. See `.claude/skills/bug-fixer/SKILL.md`.
