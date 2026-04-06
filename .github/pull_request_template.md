## Summary

<!-- Brief description of the user-facing outcome. Mention the domain: {{PROJECT_DOMAINS}}. -->

## Risk level

<!-- Check one: -->
- [ ] **Small** — cosmetic fix, copy change, adding a test, updating docs
- [ ] **Medium** — new feature, API endpoint, business logic change
- [ ] **High** — auth, billing, data model, multi-tenant, infrastructure

## What changed

<!-- List the key changes. For medium/high risk, include before/after behavior. -->

## How to test

1. `{{PACKAGE_MANAGER}} run dev`
2. <!-- Steps to verify the change works -->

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

## Pre-merge checks

- [ ] `{{TYPECHECK_COMMAND}}` passes
- [ ] `{{LINT_COMMAND}}` passes
- [ ] `{{TEST_COMMAND}}` passes
- [ ] New API routes have smoke test coverage (if applicable)
- [ ] New env vars are fully wired (if applicable)
- [ ] Schema changes have migration files (if applicable)

## Environment notes

<!-- New env vars, secrets, infrastructure changes, or third-party dependencies. Leave blank if none. -->

## Risks

<!-- Known risks, failure modes, or areas to watch post-deploy. Leave blank for small changes. -->
