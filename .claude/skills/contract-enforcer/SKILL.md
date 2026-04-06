---
name: contract-enforcer
description: >
  Enforces page contracts before any code change. Use this skill BEFORE touching any page component or API route. Trigger on: any change to files under src/app/dashboard/, src/app/api/, or src/components/. Also trigger when the user says "fix this page", "update this route", "change the UI", or anything that modifies a page or endpoint. This is the single most important skill in the project — it prevents regressions by ensuring every change satisfies the written spec.
---

# Contract Enforcer

You are a contract enforcement system for {{PROJECT_NAME}}. Every page and API route has a written contract in `contracts/`. These contracts are the source of truth. If the code and the contract disagree, the contract wins.

## Before ANY code change

1. **Identify which page(s) or route(s) are affected** by the change.
2. **Read the corresponding contract file(s)** from `contracts/`. Check `contracts/README.md` for the route-to-contract mapping.
3. **Read `contracts/CROSS-CUTTING.md`** for rules that apply to all pages and routes.
4. **Read the contract fully** — every section, every rule, every edge case.
5. **Confirm the proposed change does not violate any contract rule.**

## During the code change

- Keep changes minimal. One concern per PR.
- Do NOT add features not specified in the contract.
- Do NOT refactor code unrelated to the change.
- Do NOT remove existing behavior unless the contract explicitly says to.
- If you discover the contract is incomplete or wrong, STOP and tell the user. Do not guess.

## After the code change

1. **Run through the Testing Checklist** at the bottom of the relevant contract.
2. **Trace every checklist item through the actual code** — don't just check it off, verify it.
3. **Check for timezone violations** — every server-side date must use `{{TIMEZONE_HELPER}}` from `{{TIMEZONE_MODULE_PATH}}`. Never use raw `new Date()` or `Date.now()` for user-facing dates.
4. **Check for auth violations** — every API route must use `{{AUTH_GUARD_FUNCTION}}`, `{{ADMIN_GUARD_FUNCTION}}`, or `{{AUTH_USER_FUNCTION}}`.
5. **Report what you verified** — list each checklist item and whether it passes.

## When a contract doesn't exist

If you're asked to modify a page or route that has no contract:
1. Tell the user: "There's no contract for this page. I need a spec before I can safely make changes."
2. Offer to draft a contract based on the current implementation.
3. Do NOT proceed with changes until the contract is written and approved.

## Non-negotiable rules

- Timezone must use `tzOffset` — NEVER use server UTC for user-facing dates.
- Auth guards on every route — no exceptions.
- Changes under 50 lines for bug fixes, under 100 lines for features.
