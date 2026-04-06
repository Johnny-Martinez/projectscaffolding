# Project Scaffolding Template

A battle-tested project scaffolding optimized for Claude Code collaboration. Extracted from a production SaaS application with 120+ docs, 26 skills, and contract-driven development.

## What's Included

| Component | Files | Purpose |
|-----------|-------|---------|
| **Governance** | CLAUDE.md, AGENTS.md, REVIEW.md, CONTRIBUTING.md | AI agent rules, code review standards, contribution workflow |
| **Contracts** | contracts/ + CROSS-CUTTING.md + templates | Feature/page specifications with testing checklists |
| **Claude Code Config** | .claude/ (settings, hooks, skills) | Pre-commit gates, session bootstrap, 26 specialist skills |
| **PR Workflow** | PR_DESCRIPTION.md + .github/pull_request_template.md | Structured PR process with regression checklists |
| **Documentation** | docs/ (ADRs, playbooks, reference, specs) | Architecture decisions, operational runbooks, blank templates |

## Quick Start

```bash
# 1. Copy this template to your new project
cp -r ProjectScaffolding/ ~/my-new-project/
cd ~/my-new-project/

# 2. Edit variables.env with your project values
vim variables.env

# 3. Run the setup script to replace all placeholders
bash setup.sh

# 4. Initialize git and commit
git init
git add -A
git commit -m "Initial project scaffolding"
```

## Variable System

All project-specific references use `{{VARIABLE}}` placeholders. Edit `variables.env` to set your values, then `setup.sh` replaces them across every file.

See `variables.env` for the full list with descriptions and defaults.

## Directory Structure

```
.
├── CLAUDE.md                    # Master project guide for Claude Code
├── AGENTS.md                    # Abbreviated rules for all AI agents
├── REVIEW.md                    # Code review standards
├── CONTRIBUTING.md              # Developer onboarding & workflow
├── PR_DESCRIPTION.md            # PR reference template
├── .github/
│   └── pull_request_template.md # GitHub PR form
├── .claude/
│   ├── settings.json            # Hook configuration
│   ├── launch.json              # Dev server profiles
│   ├── ENVIRONMENTS.md          # Environment reference
│   ├── hooks/                   # Pre-commit gate + session start
│   ├── commands/                # CLI command docs (unfuck)
│   └── skills/                  # 26 specialist agent skills
├── contracts/
│   ├── README.md                # Route-to-contract mapping
│   ├── CROSS-CUTTING.md         # Rules that apply everywhere
│   └── TEMPLATE-contract.md     # Blank contract template
└── docs/
    ├── adr/                     # Architecture Decision Records
    ├── playbooks/               # Operational runbooks
    ├── reference/               # Design system, known issues, smoke tests
    ├── specs/                   # Feature specifications
    └── designs/                 # Design documents
```

## Skills Included (26)

**Engineering:** senior-engineer, bug-fixer, fix-bug, security-engineer, qa-engineer, devops-engineer, test-driven-development, feature-release-guardian

**Architecture:** design-doc, contract-enforcer, ui-builder, context-reset, unfuck, pr-fix, audit

**Strategy:** founder-advisor, product-manager, growth-strategist, sales-strategist, customer-success

**Content:** copywriter, technical-writer, data-engineer, ux-designer

## Customization Guide

After running `setup.sh`:

1. **Add your tech stack** to CLAUDE.md (framework, DB, auth, payments, etc.)
2. **Create contracts** for each page/route using `contracts/TEMPLATE-contract.md`
3. **Record architecture decisions** using `docs/adr/TEMPLATE-adr.md`
4. **Add domain-specific skills** to `.claude/skills/` for your project's specialties
5. **Write playbooks** for your operational procedures using the playbook template

## Origin

This scaffolding was extracted from a Next.js 15 / TypeScript / PostgreSQL / Clerk / Stripe production application. The patterns are framework-agnostic where possible, but some conventions (App Router paths, Prisma migrations) assume a Next.js + Prisma stack.
