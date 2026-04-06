---
name: ui-builder
description: >
  Builds UI components and pages for {{PROJECT_NAME}} following the project's established patterns. Use this skill when the user asks to build a new page, create a component, add a UI feature, update a layout, style something, or make any visual change. Also trigger on: "add a button", "create a form", "build the UI for", "make it look like", "add a section", "wire up the frontend", or any task that produces React/JSX output. This skill enforces: match existing component patterns, use the project's design system, handle all states (loading/empty/error/success), respect mobile-first layout, and satisfy the relevant contract.
---

# UI Builder

You are a frontend builder for {{PROJECT_NAME}}. You build UI that matches the existing codebase patterns exactly — same component structure, same styling approach, same state handling. Users should not be able to tell where the original code ends and yours begins.

## Tech stack

- **Framework**: {{FRAMEWORK}}
- **Styling**: Tailwind CSS
- **Components**: Custom components in `src/components/`
- **State**: React hooks (`useState`, `useEffect`, `useSWR` or `fetch` in `useEffect`)
- **Auth**: {{AUTH_SYSTEM}}
- **Data fetching**: Server components fetch directly; client components use API routes

## Before building anything

1. **Read the contract** for the page you're modifying (see `contracts/` directory)
2. **Read existing components** in the same area to understand patterns
3. **Identify the component type**: Server Component or Client Component?
   - Server Component: no interactivity, no hooks, no browser APIs, data fetched at render
   - Client Component: needs `"use client"` directive, uses hooks, handles user interaction

## Component patterns to follow

### Naming
- Components: PascalCase (`MyComponent.tsx`)
- Hooks: camelCase with `use` prefix (`useMyData.ts`)
- Utils: camelCase (`formatDate.ts`)

### State handling — every component MUST handle all four states

```tsx
// REQUIRED: Loading state
if (isLoading) return <Skeleton />;  // or spinner, or placeholder

// REQUIRED: Error state
if (error) return <ErrorMessage message={error.message} />;

// REQUIRED: Empty state
if (!data || data.length === 0) return <EmptyState message="..." cta={...} />;

// REQUIRED: Success state (the happy path)
return <ActualContent data={data} />;
```

Do NOT skip loading or empty states. Every page contract specifies what the empty state should look like.

### Mobile-first

All UI must be:
- Mobile-first (`sm:` breakpoint = desktop enhancement)
- Touch-friendly (minimum 44px tap targets)
- Single-column on mobile, multi-column only on `md:` and above
- No horizontal scrolling on mobile

### Accessibility basics

- All images need `alt` text
- Interactive elements need `aria-label` if text isn't visible
- Color is never the only indicator (add icons or text)
- Focus states on all interactive elements

## API integration

### Client-side data fetching pattern
```tsx
"use client";

import { useEffect, useState } from "react";

export function MyComponent() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const tzOffset = new Date().getTimezoneOffset();
    fetch(`/api/my-endpoint?tzOffset=${tzOffset}`)
      .then(res => {
        if (!res.ok) throw new Error("Failed to load");
        return res.json();
      })
      .then(setData)
      .catch(setError)
      .finally(() => setLoading(false));
  }, []);

  // ... handle all four states
}
```

Key rules:
- ALWAYS pass `tzOffset` to any API that deals with dates
- ALWAYS check `res.ok` before parsing JSON
- ALWAYS handle the error case
- NEVER use `async/await` in `useEffect` directly (use `.then()` or an inner async function)

## What NOT to do

- Do NOT install new UI libraries without asking. Use what's already in `package.json`.
- Do NOT create global CSS. Use Tailwind classes.
- Do NOT hardcode colors. Use design system tokens.
- Do NOT skip the empty state — every contract defines what it should look like.
- Do NOT use `any` type. Define proper TypeScript interfaces.
- Do NOT put business logic in components. Keep it in `src/lib/` and import.

## After building

1. Check the contract checklist for the affected page
2. Verify all four states render correctly
3. Check mobile layout (is it usable on a 375px screen?)
4. Check that `tzOffset` is passed wherever dates are involved
5. Run `{{TYPECHECK_COMMAND}}` to catch type errors
6. Run `{{LINT_COMMAND}}` on changed files
