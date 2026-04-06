# Smoke Testing

Post-deploy verification tests that confirm the application is functioning.

## Running locally

```bash
{{PACKAGE_MANAGER}} run smoke:prod        # Unauthenticated smoke tests
{{PACKAGE_MANAGER}} run smoke:prod:auth   # Authenticated smoke tests
```

## What's tested

<!-- List your smoke test endpoints and what they verify -->

| Test | Endpoint | Verifies |
|------|----------|----------|
| Health check | `GET /api/health` | App is running, DB is connected |
| <!-- Add more --> | | |

## CI Integration

- On deploy to production: smoke tests run automatically after service stability
- If smoke tests fail: automatic rollback to previous version
