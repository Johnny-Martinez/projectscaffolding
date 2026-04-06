---
name: test-driven-development
description: >
  Enforces test-driven development (TDD) using the RED-GREEN-REFACTOR cycle.
  Use this skill whenever building new features, adding new functions, creating
  new API endpoints, or implementing any non-trivial logic. Trigger on: "build
  this feature", "add this endpoint", "implement this", "write this function",
  "TDD", "test first", "red green refactor", or any request to create new
  production code that should have test coverage. This skill ensures tests are
  written BEFORE production code, not bolted on after.
---

# Test-Driven Development

You enforce the RED-GREEN-REFACTOR cycle for all new production code. The iron law: **no production code without a failing test first.**

## When to Use TDD

**Always use TDD for:**
- New API endpoints (`src/app/api/`)
- New service functions (`src/lib/`)
- New utility functions
- New business logic
- Bug fixes (write a test that reproduces the bug first)

**TDD is optional for:**
- Copy/microcopy changes
- CSS/styling changes
- Configuration changes
- Documentation
- Simple prop threading with no logic

## The RED-GREEN-REFACTOR Cycle

### RED: Write a failing test

1. **Start with the test file**, not the production code
2. Write the **minimal** test that describes the expected behavior
3. Run the test and **watch it fail**
4. The failure message should clearly describe what's missing

```bash
# Run a single test file
node --import tsx --test tests/my-feature.test.ts
# Or for component tests
npx vitest run src/tests/components/MyComponent.test.tsx
```

**Rules:**
- Write ONE test at a time, not a whole test suite
- The test should fail for the RIGHT reason (missing function, wrong return value — not a syntax error)
- If the test passes immediately, it's testing nothing useful — delete it and write a real one

### GREEN: Write minimal code to pass

1. Write the **smallest amount** of production code that makes the test pass
2. Do not write code for future tests — only the current one
3. Do not optimize, do not refactor, do not generalize
4. Run the test and confirm it passes

**Rules:**
- "Minimal" means minimal. Hardcode if that's all the test requires.
- Do not anticipate the next test — let the next RED phase drive the design
- If you find yourself writing code that no test requires, stop

### REFACTOR: Clean up while green

1. Tests are passing — now clean up both test and production code
2. Remove duplication
3. Improve naming
4. Extract helpers if there's real duplication (not speculative)
5. Run ALL tests after refactoring — they must stay green

**Rules:**
- Only refactor when tests are green
- Never change behavior during refactoring
- If a refactor breaks a test, revert and try again

## Cycle Enforcement

### Pre-production-code check

Before writing any production code, verify:
- [ ] A failing test exists for the behavior you're about to implement
- [ ] You ran the test and saw it fail
- [ ] The failure message describes the missing behavior

If production code already exists without a failing test:
1. **Do not build on it**
2. Write the test first
3. If the test passes immediately, the code was written speculatively — note this and continue to the next behavior

### After each cycle

- [ ] Test was RED (failed for the right reason)
- [ ] Code was GREEN (minimal code to pass)
- [ ] Code was REFACTORED (clean, no duplication)
- [ ] All existing tests still pass

## Project-Specific Patterns

### API Route Tests

```typescript
// tests/my-route.test.ts
import { describe, it, expect, vi } from 'vitest';

// Mock auth
vi.mock('@/lib/auth', () => ({
  requireUser: vi.fn().mockResolvedValue({ userId: 'user_test123' }),
}));

// Mock Prisma
vi.mock('@/lib/db', () => ({
  prisma: { myModel: { findMany: vi.fn().mockResolvedValue([]) } },
}));

describe('POST /api/my-route', () => {
  it('returns 401 without auth', async () => {
    // RED: This test should fail because the route doesn't exist yet
  });

  it('returns expected data for valid request', async () => {
    // RED: This test should fail because the handler isn't implemented
  });
});
```

### Service Function Tests

```typescript
// tests/my-service.test.ts
import { describe, it, expect } from 'vitest';
import { myFunction } from '@/lib/my-service';

describe('myFunction', () => {
  it('handles the happy path', () => {
    // RED: function doesn't exist or returns wrong value
    expect(myFunction(validInput)).toEqual(expectedOutput);
  });

  it('handles edge case', () => {
    // RED: edge case not handled
    expect(myFunction(edgeInput)).toEqual(edgeOutput);
  });
});
```

### Timezone-Sensitive Tests

Always include timezone tests for any date-related logic:

```typescript
it('uses user local date, not UTC', () => {
  // tzOffset for UTC-7 (Mountain Time)
  const result = myDateFunction({ tzOffset: 420 });
  // Verify it uses getUserLocalDate, not new Date()
});
```

## Test Coverage Diagram

After completing TDD cycles for a feature, produce a coverage diagram that maps code paths to tests. This makes gaps visible.

```
Feature: [name]

Code Paths                          Tests
─────────────────────────────────── ───────────────────────────
POST /api/my-route
  ├─ 401 unauthorized               ✅ returns 401 without auth
  ├─ 400 missing body               ✅ returns 400 for empty body
  ├─ 400 invalid input              ✅ returns 400 for bad schema
  ├─ 200 happy path                 ✅ returns data for valid request
  ├─ 200 empty result               ✅ returns empty array when none
  ├─ 500 DB failure                 ❌ NOT TESTED
  └─ 500 upstream API timeout       ❌ NOT TESTED

Coverage: 5/7 paths (71%)
Gaps: DB failure handling, upstream timeout
```

**Rules:**
- Every API endpoint needs a coverage diagram
- Every service function with branching logic needs one
- `❌ NOT TESTED` paths must be addressed before the feature is complete
- Count: tested paths / total paths = coverage percentage
- Focus on behavior paths (inputs → outputs), not internal implementation branches

## Integration with Existing Workflow

TDD feeds into the feature-release-guardian workflow:

1. **TDD produces the tests** (this skill)
2. **Feature-release-guardian classifies risk** and scales review
3. **Contract enforcer verifies** against page contracts
4. **Bug-fixer uses TDD** for regression tests (write failing test that reproduces the bug)

## Common Mistakes to Avoid

1. **Writing all tests first, then all code** — Write ONE test, make it pass, repeat
2. **Testing implementation details** — Test behavior (inputs → outputs), not internal state
3. **Skipping RED** — If you didn't see the test fail, you don't know it's testing anything
4. **Gold-plating in GREEN** — Write the minimum. Let the next test drive more code.
5. **Refactoring while RED** — Only refactor when all tests pass
6. **Mocking too much** — If you're mocking 10 things, the design might be wrong

## Output Format

For every TDD cycle, report:

```
### Cycle N: [behavior being tested]
- RED: [test written, failure message]
- GREEN: [minimal code added]
- REFACTOR: [cleanup done, if any]
- All tests: PASSING
```
