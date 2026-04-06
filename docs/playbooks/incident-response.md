# Incident Response

## Severity Classification

| Severity | Definition | Response Time | Examples |
|----------|-----------|---------------|----------|
| **SEV-1** | Service down, data loss, security breach | Immediate | App unreachable, database corruption, credential leak |
| **SEV-2** | Major feature broken for all users | < 1 hour | Auth broken, billing errors, data not saving |
| **SEV-3** | Feature degraded or broken for some users | < 4 hours | Slow queries, intermittent errors, UI bugs |
| **SEV-4** | Minor issue, workaround exists | Next business day | Cosmetic bugs, non-blocking UX issues |

## Triage

1. **Identify severity** using the table above
2. **Check monitoring** — observability dashboard, error tracking, logs
3. **Identify blast radius** — how many users are affected?
4. **Determine root cause category**: code bug, infrastructure, third-party service, data issue

## Resolution Process

### SEV-1 / SEV-2

1. **Acknowledge** — post in team channel that you're investigating
2. **Assess** — is a rollback the fastest path to recovery?
3. **If rollback**: revert the most recent deploy or PR
4. **If hotfix**: write the minimal fix, get one review, deploy
5. **Verify** — confirm the issue is resolved via monitoring + manual check
6. **Communicate** — update the team on resolution

### SEV-3 / SEV-4

1. **Create a ticket** with reproduction steps
2. **Fix using the bug-fixer workflow** (`.claude/skills/bug-fixer/SKILL.md`)
3. **Deploy normally** through the PR process

## Post-Incident

For SEV-1 and SEV-2:

1. **Timeline** — what happened, when, in what order
2. **Root cause** — the specific technical failure
3. **Impact** — users affected, duration, data impact
4. **What we did** — steps taken to resolve
5. **What we'll do** — preventive measures (test, monitoring, guard)

## Rollback Procedure

```bash
# Find the last known good deploy
git log --oneline -10

# Revert to the previous commit
git revert HEAD --no-edit

# Push and deploy
git push origin main
# Monitor deploy pipeline and smoke tests
```

## Known Failure Modes

<!-- Add project-specific failure modes as you encounter them -->

| System | Failure Mode | Detection | Recovery |
|--------|-------------|-----------|----------|
| Database | Connection pool exhaustion | Error rate spike in logs | Restart application |
| Auth | Token expiry loop | Users report redirect loops | Clear session, check auth config |
| Deploy | Task definition mismatch | Health check failures | Rollback to previous task def |
