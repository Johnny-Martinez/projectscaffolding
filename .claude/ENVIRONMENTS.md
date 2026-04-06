# {{PROJECT_NAME}} Environments Reference

## Worktree Layout

{{PROJECT_NAME}} uses git worktrees for parallel development. Each worktree has its own working tree and `.claude/` directory.

### Verifying your context

```bash
# Which worktree am I in?
git rev-parse --show-toplevel

# Which branch?
git branch --show-current
```

### Key rules

- Worktrees share git objects but have **independent working trees**
- Files in the main repo are NOT automatically available in worktrees
- **`.env` must be copied into every worktree before starting the dev server**
- **`{{PACKAGE_MANAGER}} install` must be run in every worktree** — `node_modules/` is not shared
- The dev server (port {{DEV_SERVER_PORT}}) can only run from one location at a time

---

## Local Development

| Property | Value |
|----------|-------|
| URL | `http://localhost:{{DEV_SERVER_PORT}}` |
| Config | `.env` file (copy from `.env.example`, fill real values) |
| Database | Local PostgreSQL via `DATABASE_URL` in `.env` |
| Start | `{{PACKAGE_MANAGER}} run dev` |

**Never use `.env.example` directly** — it contains placeholder garbage. Always copy to `.env` and fill with real values.

---

## Production

| Property | Value |
|----------|-------|
| URL | `{{PRODUCTION_URL}}` |
| Terraform dir | `infra/terraform/envs/prod/` |
| AWS Account | `{{AWS_ACCOUNT_ID}}` |
| AWS Profile | `{{AWS_PROFILE}}` (ALWAYS use `--profile {{AWS_PROFILE}}`) |
| AWS Region | `{{AWS_REGION}}` |
| Deploy | GitHub Actions `deploy.yml` → {{DEPLOY_TARGET}} |

### Production deploy sequence

1. Merge PR to `main`
2. `deploy.yml` triggers: build Docker image, push to ECR
3. Update task definition with new image
4. Rolling deploy
5. Run smoke tests (`{{SMOKE_TESTS_SCRIPT}}`)
6. If smoke tests fail → automatic rollback

---

## AWS Secret Naming Conventions

### Secrets Manager (sensitive values)

Prefixed with `{{SECRET_NAME_PREFIX}}`:

```
{{SECRET_NAME_PREFIX}}stripe-secret-key
{{SECRET_NAME_PREFIX}}database-url
```

### SSM Parameter Store (non-secret config)

Path-based, under `{{SSM_PARAMETER_PREFIX}}`:

```
{{SSM_PARAMETER_PREFIX}}app-url
```

### Terraform wiring

- Secrets → `secret_names` list in `infra/terraform/envs/prod/variables.tf`
- Config → `app_parameter_environment_variables` in the same file
- Both are injected into the task definition by Terraform

---

## Verification Commands

```bash
# Confirm you're using the right AWS account
aws sts get-caller-identity --profile {{AWS_PROFILE}}
# Should show account {{AWS_ACCOUNT_ID}}

# List secrets
aws secretsmanager list-secrets --profile {{AWS_PROFILE}} --region {{AWS_REGION}}
```

---

## Environment Variable Checklist

When adding a new env var, ALL of these must be updated:

1. `{{ENV_VALIDATION_PATH}}` — Zod schema
2. `{{ENV_MANIFEST_SCRIPT}}` — manifest entry
3. `.env.example` — placeholder value
4. **Secrets** → `secret_names` in Terraform + store in AWS Secrets Manager
5. **Config** → `app_parameter_environment_variables` in Terraform
6. **`NEXT_PUBLIC_*`** → Dockerfile `ARG` + `ENV`, `deploy.yml` build-args
