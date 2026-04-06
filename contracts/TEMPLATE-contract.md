# [Feature/Page Name] — Contract

> `[URL path]` — [One-line description of what this page/feature does]

---

## Purpose

<!-- What is this page/feature for? Who uses it? What problem does it solve? -->

---

## Sections

<!-- Break down each UI section or feature state. Be specific about:
  - What data is displayed
  - What actions are available
  - What happens on each action
  - Edge cases and special states
-->

### Section 1: [Name]

<!-- Description, behavior, rules -->

### Section 2: [Name]

<!-- Description, behavior, rules -->

---

## API Dependencies

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/...` | GET | <!-- What it fetches --> |
| `/api/...` | POST | <!-- What it creates/updates --> |

---

## States

| State | Behavior |
|-------|----------|
| **Loading** | <!-- What the user sees while data loads --> |
| **Empty** | <!-- What the user sees with no data --> |
| **Error** | <!-- What the user sees on failure --> |
| **Success** | <!-- The happy path --> |

---

## Rules

<!-- Domain-specific rules for this feature. Examples:
  - Data validation rules
  - Business logic constraints
  - Security requirements
  - Timezone handling requirements
-->

---

## Testing Checklist

- [ ] Happy path renders correctly
- [ ] Loading state shows skeleton/spinner
- [ ] Empty state shows helpful CTA
- [ ] Error state shows friendly message with retry
- [ ] Auth guard prevents unauthorized access
- [ ] Tenant isolation prevents cross-user data leaks
- [ ] Mobile layout works on 375px screen
- [ ] `tzOffset` is passed for any date-sensitive API calls
- [ ] <!-- Add feature-specific checks -->
