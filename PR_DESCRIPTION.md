# PR Description Template

Use this template for product or platform changes in the {{PROJECT_NAME}} codebase.

## Summary

- Briefly describe the user-facing outcome.
- Mention whether the change touches {{PROJECT_DOMAINS}}.

## Current product context

- App stack: {{FRAMEWORK}}, {{LANGUAGE}}, {{DATABASE}}
- Core integrations: {{AUTH_SYSTEM}}, {{PAYMENT_SYSTEM}}, {{OBSERVABILITY}}
- Deployment path: {{DEPLOY_TARGET}}

## How to test locally

1. `{{PACKAGE_MANAGER}} install`
2. `{{PACKAGE_MANAGER}} run db:push`
3. `{{PACKAGE_MANAGER}} run db:seed`
4. `{{LINT_COMMAND}}`
5. `{{TYPECHECK_COMMAND}}`
6. `{{TEST_COMMAND}}`
7. Run the app with `{{PACKAGE_MANAGER}} run dev`

## Environment and dependency notes

- Mention any new env vars required.
- Call out third-party credential dependencies.
- Note if the change is safe without third-party credentials in local dev.

## Risks

- List behavior regressions to watch for.
- Mention any migration, webhook, or background-job impacts.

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

## Review checklist

- [ ] Happy path works
- [ ] Auth and permissions still behave correctly
- [ ] Billing and entitlements are unaffected or explicitly covered
- [ ] Docs were updated if behavior or setup changed

> See [docs/feature-release-playbook.md](docs/feature-release-playbook.md) for the full risk-scaled process.
