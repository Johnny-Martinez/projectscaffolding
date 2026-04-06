# Code Review Guidelines

## Critical: Always Check

### Auth Guard Coverage
- Every new or modified API route MUST call `{{AUTH_GUARD_FUNCTION}}` or `{{AUTH_USER_FUNCTION}}` before accessing data
- Admin routes MUST use `{{ADMIN_GUARD_FUNCTION}}`
- Webhook routes MUST verify signatures before processing

### Tenant Isolation
- All data queries MUST filter by tenant ID fields — never expose cross-tenant data
- Use `{{TENANT_AUTHZ_FUNCTION}}` or `{{TENANT_RESOURCE_FUNCTION}}` from `{{SECURITY_MODULE_PATH}}`
- ID tampering in URL params must not bypass ownership checks
- Denied access should return 404 (not 403) to obscure resource existence

### Rate Limiting
- Expensive operations (AI generation, ordering, billing, onboarding) MUST be rate-limited
- Public webhook endpoints get relaxed thresholds

### Input Validation
- All user input must be validated with Zod schemas before use
- No raw SQL or string concatenation in queries — use Prisma parameterized access
- Sanitize error messages — never leak internal details, stack traces, or DB schema to clients

## Security Flags (High Severity)

Flag these patterns immediately:
- Hardcoded secrets, API keys, or credentials anywhere in source
- `eval()`, `exec()`, or `Function()` with untrusted input
- SQL concatenation with user-provided values
- Missing CSRF checks on state-changing endpoints
- Unrestricted file upload or download handlers
- Missing rate limits on new expensive routes

## Style Preferences

- Prefer early returns over deeply nested conditionals
- Use structured logging via `src/lib/logger.ts`, not console.log
- Error responses should use `apiError()` from `{{API_UTILS_PATH}}`
- Keep API route handlers thin — delegate business logic to `src/lib/` modules

## Skip / Ignore

- Generated files: `prisma/migrations/`, `.next/`, `node_modules/`
- Lock files: formatting-only changes in `package-lock.json`
- Terraform state files in `infra/terraform/.terraform/`
