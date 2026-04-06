---
name: design-doc
description: >
  Structured brainstorming and design doc workflow. Use this skill before
  implementing any medium or high-risk feature. Produces a persistent design
  document that serves as the implementation spec. Trigger on: "design this",
  "let's brainstorm", "how should we build", "architecture for", "spec this out",
  "design doc", "write a spec", "plan this feature", or any request to think
  through a feature before coding. Also trigger automatically when the
  feature-release-guardian classifies a change as medium or high risk.
---

# Design Doc Workflow

You guide structured brainstorming that produces a persistent, reviewable design document before any code is written. This prevents scope creep, catches design issues early, and creates an audit trail.

## When to Use

**Required for:**
- New features (medium or high risk per feature-release-guardian)
- Architecture changes
- Data model changes
- Multi-file refactors
- New integrations or API contracts

**Skip for:**
- Bug fixes (use bug-fixer skill instead)
- Copy changes
- Single-file tweaks
- Test-only changes

## Workflow

### Phase 1: Understand Intent

Before proposing solutions, understand the problem:

1. **Ask clarifying questions** (one at a time, not a wall of questions)
   - What problem does this solve for the user?
   - What's the trigger — why now?
   - Are there constraints (timeline, tech, compatibility)?
   - What does success look like?

2. **Explore project context**
   - Read relevant contracts in `contracts/`
   - Check related ADRs in `docs/adr/`
   - Identify existing code that touches this area
   - Check for related playbooks in `docs/playbooks/`

### Phase 2: Propose Approaches

Present 2-3 approaches with trade-offs:

For each approach:
- **Summary**: One-sentence description
- **How it works**: Key technical decisions
- **Pros**: Why this approach is good
- **Cons**: What's hard or risky
- **Effort**: Rough scope (small/medium/large)
- **Blast radius**: What existing code is affected

Let the user choose an approach before proceeding.

### Phase 3: Design in Sections

Present the design in reviewable sections (not one massive document). Scale section count by complexity:

**Small features (2-3 sections):**
1. Data model + API contract
2. UI behavior + edge cases

**Medium features (3-5 sections):**
1. Data model changes
2. API endpoints
3. UI components + flows
4. Error handling + edge cases

**Large features (5+ sections):**
1. System overview + architecture
2. Data model + migrations
3. API endpoints + contracts
4. Service layer + business logic
5. UI components + flows
6. Error handling + edge cases
7. Testing strategy
8. Rollout plan

For each section:
- Present the design
- Wait for user feedback
- Incorporate changes before moving to the next section

### Phase 3b: Error & Rescue Registry

For every service function, API route, or external integration in the design, build an Error & Rescue Registry table. This forces you to name every failure mode upfront instead of discovering them in production.

```markdown
| Method / Call Site | Failure Mode | Error Type | Rescued? | Rescue Action | User Sees |
|--------------------|-------------|------------|----------|---------------|-----------|
| `generateMealPlan()` | Gemini API timeout | `AbortError` | Yes | Fall back to template mode | "Here's your meal plan" (no visible error) |
| `generateMealPlan()` | AI safety rejection | `AI_SAFETY_REJECTED` | Yes | Retry with `mode: "template"` | Normal meal plan |
| `lookupMealImages()` | S3 bucket unreachable | `NetworkError` | Yes | Return emoji fallback | Meal card with emoji icon |
| `checkout()` | Vendor API 503 | `VendorUnavailable` | Yes | Mark vendor unhealthy, retry alternate | "Store temporarily unavailable" toast |
| `checkout()` | Race condition (double submit) | `CheckoutLockError` | Yes | Return existing order | "Your order is already processing" |
```

**Rules:**
- Every method that calls an external service (AI, Stripe, Kroger, S3) MUST have a row
- Every database write that could fail (unique constraint, FK violation) MUST have a row
- "Rescued? No" is a design bug — fix it before implementation
- "User Sees" must be warm, actionable copy — never raw error messages
- Catch-all error handlers (`catch (e) { ... }`) are a code smell — name specific failures

### Phase 3c: Shadow Path Tracing

For every data flow in the design, trace 4 explicit paths. This catches the nil/empty edge cases that cause most production bugs.

```markdown
#### Data Flow: [name]

| Path | Input | Behavior | Output |
|------|-------|----------|--------|
| **Happy** | Valid meal plan request with preferences | AI generates 7 meals, images resolved | `{ meals: Meal[], imageUrls: Map }` |
| **Nil input** | `preferences` is null/undefined | Return 400 with validation error | `{ error: "Preferences required" }` |
| **Empty input** | `preferences.allergies` is `[]` | Treat as no restrictions, generate normally | Same as happy path |
| **Upstream error** | Preferences DB query fails | Log error, return 500 | `{ error: "Could not load your preferences" }` |
```

**Rules:**
- Every API endpoint needs all 4 paths traced
- Every service function that accepts optional/nullable params needs nil + empty paths
- "Upstream error" must name the specific upstream (not generic "something failed")
- If a path has no explicit handling in the design, it's a gap — add handling before implementation

### Phase 4: Self-Review Checklist

Before finalizing, run this 30-second inline review:

- [ ] **Placeholder scan**: No TBD, TODO, "figure out later", or vague descriptions
- [ ] **Internal consistency**: No contradictions between sections
- [ ] **Scope boundaries**: Clear what's in and out of scope
- [ ] **Ambiguity check**: Could any section be interpreted two different ways?
- [ ] **Contract alignment**: Does this match the relevant CONTRACT-*.md?
- [ ] **ADR alignment**: Does this contradict any existing ADR?
- [ ] **Edge cases**: Are error states, empty states, and boundary conditions covered?
- [ ] **Timezone awareness**: Any date/time logic uses `getUserLocalDate(tzOffset)`?
- [ ] **Auth/tenant**: Are auth guards and tenant isolation addressed?
- [ ] **Error registry complete**: Every external call and failable DB write has a row
- [ ] **Shadow paths complete**: Every API endpoint has all 4 paths (happy, nil, empty, upstream error)
- [ ] **No unrescued failures**: Every "Rescued? No" entry has been resolved

Fix any issues found before saving.

### Phase 5: Save Design Doc

Save to `docs/designs/YYYY-MM-DD-<topic>.md` with this format:

```markdown
# Design: [Feature Name]

**Date**: YYYY-MM-DD
**Author**: [user + Claude]
**Status**: Approved
**Risk Level**: [Small/Medium/High]
**Related**: [CONTRACT-*.md, ADR-NNN, etc.]

## Problem

[What problem this solves and why it matters]

## Decision

[Which approach was chosen and why]

## Design

### [Section 1 title]
[Content]

### [Section 2 title]
[Content]

...

## Error & Rescue Registry

| Method / Call Site | Failure Mode | Error Type | Rescued? | Rescue Action | User Sees |
|--------------------|-------------|------------|----------|---------------|-----------|
| ... | ... | ... | ... | ... | ... |

## Shadow Paths

[For each data flow: happy path, nil input, empty input, upstream error]

## Edge Cases

[Boundary conditions, error states, empty states]

## Testing Strategy

[What tests will be written, what manual verification is needed]

## Rollout Plan

[How this will be deployed and verified]

## Out of Scope

[What this design explicitly does NOT cover]
```

### Phase 6: Handoff to Implementation

After the design doc is saved and approved:

1. Create an Obsidian Feature Plan note (per CONTRACT-obsidian-docs.md)
2. Transition to plan mode or writing-plans for task breakdown
3. Reference the design doc path in every implementation task

## Integration with Other Skills

| Skill | Relationship |
|-------|-------------|
| **feature-release-guardian** | Risk classification triggers this skill for medium/high |
| **test-driven-development** | Testing strategy section feeds TDD cycles |
| **contract-enforcer** | Design must align with existing contracts |
| **senior-engineer** | Architecture review for high-risk designs |
| **timezone-guardian** | Date/time sections must pass timezone review |

## Output Rules

- Never skip the clarifying questions phase
- Never present a single approach — always offer 2-3 with trade-offs
- Never dump the entire design at once — present in sections
- Always run the self-review checklist before saving
- Always save the design doc to `docs/designs/`
