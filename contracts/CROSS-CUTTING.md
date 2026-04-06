# Cross-Cutting Concerns

Rules that apply to **every** page and API route in {{PROJECT_NAME}}.

---

## Timezone

**Rule**: Never use `new Date()` server-side for user-facing dates. Always use `{{TIMEZONE_HELPER}}` from `{{TIMEZONE_MODULE_PATH}}`.

- Client sends `tzOffset` (from `new Date().getTimezoneOffset()`) with every request
- Server uses `{{TIMEZONE_HELPER}}` to resolve the user's local date
- All date comparisons, grouping, and display use the resolved local date

### Routes requiring `tzOffset`

<!-- Add your timezone-sensitive routes here -->

---

## Auth Guards

**Rule**: Every API route must call an auth guard before accessing data.

| Guard | Use When |
|-------|----------|
| `{{AUTH_GUARD_FUNCTION}}` | Standard authenticated route — throws 401 if not logged in |
| `{{ADMIN_GUARD_FUNCTION}}` | Admin-only route — requires elevated auth |
| `{{AUTH_USER_FUNCTION}}` | Soft check — returns user or null (for optional auth) |

Dashboard pages use `requireUserForPage()` or a layout-level guard.

---

## Tenant Isolation

**Rule**: All data queries must filter by tenant ID. Never expose cross-tenant data.

Use `{{TENANT_AUTHZ_FUNCTION}}` / `{{TENANT_RESOURCE_FUNCTION}}` / `{{TENANT_SCOPE_FUNCTION}}` from `{{SECURITY_MODULE_PATH}}`.

- Denied access → audit-logged, returns 404 (not 403) to obscure resource existence.

---

## Error Responses

Use consistent error response helpers from `{{API_UTILS_PATH}}`:

- Success: `apiSuccess(data)` → `{ data, ok: true }`
- Error: `apiError(message, status)` → `{ error: message, ok: false }`
- Never leak stack traces, SQL, or internal details in error responses.

---

## Error Boundary Pages

- Every `src/app/dashboard/*/` directory should have an `error.tsx` boundary
- Global fallback: `src/app/global-error.tsx`
- Error boundaries show: friendly message, retry button, support contact (`{{SUPPORT_EMAIL}}`)
- Never show raw error messages to users

---

## Copy & Microcopy Standards

- **Warm, not robotic**: "Here's your plan for the week" not "Meal plan generated successfully"
- **Actionable, not descriptive**: "Add items to get started" not "Your list is empty"
- **No internal jargon**: Developer terms like internal scores, debug info, or system names must never appear in the UI
- Use formatting helpers from `src/lib/` instead of raw data values

---

## PR Standards

- Every PR uses the template at `.github/pull_request_template.md`
- Risk level must be classified (Small / Medium / High)
- Regression checklist must be completed
- Pre-merge checks must pass: `{{TYPECHECK_COMMAND}}`, `{{LINT_COMMAND}}`, `{{TEST_COMMAND}}`
