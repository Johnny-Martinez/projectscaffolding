# Contracts

Page and API route specifications for {{PROJECT_NAME}}. **Read the relevant contract before modifying any page or API route.**

## Route-to-Contract Map

| Page / Route | Contract |
|---|---|
| <!-- Add your routes here --> | <!-- Link to CONTRACT-*.md --> |

## Cross-Cutting Concerns

**Always read [CROSS-CUTTING.md](CROSS-CUTTING.md)** — it covers rules that apply to every page and route:

- Timezone handling (`{{TIMEZONE_HELPER}}`)
- Auth guard patterns (`{{AUTH_GUARD_FUNCTION}}`, `{{ADMIN_GUARD_FUNCTION}}`)
- Copy standards (no internal jargon in UI)
- Error classification and formatting helpers

## Creating a New Contract

Copy `TEMPLATE-contract.md` and fill in the sections for your new page or route.
