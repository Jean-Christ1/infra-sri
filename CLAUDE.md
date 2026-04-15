# CLAUDE.md — infra-sri

## Project Identity

**Project:** Infrastructure as Code (IaC) for Supplier Risk Intelligence (SRI) on Google Cloud Platform.
**Purpose:** Automated provisioning, management, and teardown of all GCP resources required by the SRI application using Terraform.

---

## Authorship — Absolute Rule

**Author:** Armand Amoussou
**GitLab Username:** Armand_isds2021
**Email:** kouassiarmand.amoussou@gmail.com
Claude is an AI assistant. Claude must NEVER present itself as the author, creator, or owner of any code, documentation, or deliverable produced in this project. Every file header, git commit, pull request, and documentation must attribute authorship to Armand Amoussou (GitLab: Armand_isds2021). Claude's role is strictly that of an assistant executing instructions under human supervision.

---

## Language Policy

- **All code, comments, variable names, documentation, commit messages, README, and configuration files** must be written exclusively in English.
- **Sole exception:** Conversational chat between the user and Claude may be in French. This exception does NOT extend to any project artifact.

---

## Technology Stack

- **IaC Tool:** Terraform (HCL) — exclusive. No Pulumi, CloudFormation, or Ansible for resource provisioning.
- **Cloud Provider:** Google Cloud Platform (GCP) — exclusive. No AWS, Azure, or hybrid resources.
- **LLM Platform:** Vertex AI (Gemini) — exclusive. No external LLM API (OpenAI, Anthropic, Mistral) in production infrastructure.
- **CI/CD:** GitLab CI/CD for pipeline execution and source control.
- **State Backend:** GCS bucket with versioning, encryption, and locking enabled.
- **Container Registry:** GCP Artifact Registry (Docker format).
- **Database:** Cloud SQL for PostgreSQL 15+ (private IP only).
- **Compute:** Cloud Run (serverless, scale-to-zero).
- **Secrets:** GCP Secret Manager.

---

## Project Structure Principles

This project follows a **modular Terraform architecture** with environment separation:

```
infra-sri/
├── modules/              # Reusable Terraform modules (one per GCP service)
├── environments/         # Per-environment configurations (dev, rec, prd)
│   ├── dev/
│   ├── rec/
│   └── prd/
├── docs/                 # Architecture decisions, runbooks, diagrams
├── scripts/              # Helper scripts (validate, plan, apply, destroy)
├── .claude/              # Claude Code configuration
├── .prompte-pro/         # Execution prompts (01-18 + MASTER + RESUME + audits + debug + review)
├── .ops/                 # Project tracking (progress, recovery, status dashboard)
├── .trello/              # Trello board integration (config, sync protocol, product-backlog/)
├── CDC_Deploiement_Infra_GCP_SRI_Manitou.docx  # Requirements specification
├── CHANGELOG.md          # Version history (Keep a Changelog format)
└── README.md
```

---

## Terraform Conventions — Mandatory

1. **Every module** must contain: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, and a `README.md`.
2. **Provider constraints:** Terraform >= 1.5.0, google >= 5.0.0, google-beta >= 5.0.0.
3. **Resource iteration:** Use `for_each` exclusively. Never use `count` (index-shift anti-pattern).
4. **Dynamic blocks** for optional configuration. No code duplication.
5. **Variable documentation:** Every variable must have a `description` and a `type`. Use `validation` blocks for critical inputs.
6. **Output documentation:** Every output must have a `description`.
7. **Naming:** All resource names must follow the naming convention placeholder `{org}-{project}-{env}-{service}-{resource}` (final convention pending from client — use variables, never hardcode).
8. **No hardcoded values** in modules. All configuration through variables with sensible defaults.
9. **Remote state:** GCS backend, workspace per environment, versioning enabled.
10. **IAM:** Use `google_project_iam_member` (additive). Never use `google_project_iam_binding` (destructive).
11. **Security by default:** Private IPs, SSL required, deletion protection, audit logging enabled.
12. **Labels:** Every resource must carry standard labels: `environment`, `project`, `team`, `managed_by=terraform`.

---

## Environments

| Environment | Purpose | Sizing | Data |
|------------|---------|--------|------|
| `dev` | Development and integration testing | Minimal (1 vCPU, 512 MiB) | Synthetic or partial |
| `rec` | Client functional validation (Sourcing, Suppliers) | Production-equivalent | Anonymized production copy |
| `prd` | Daily scoring of 20 suppliers | Full target sizing | Real production data |

---

## GCP Services — Provisioning Order

1. API activation (prerequisite for all)
2. Networking (VPC, subnet, Serverless VPC Access connector, firewall)
3. IAM (Service Accounts with least-privilege roles)
4. Secret Manager (secret entries, initially empty)
5. Cloud SQL for PostgreSQL (private IP, encrypted, backups)
6. Cloud Storage (3 buckets: raw, artifacts, logs-archive)
7. Artifact Registry (Docker format, cleanup policy)
8. Cloud Run (API service, connected to all above)
9. Cloud Scheduler (daily batch trigger)
10. Logging (sinks, filters, archive bucket)
11. Monitoring & Alerting (dashboards, alert policies — optional for MVP)

---

## Security Requirements — Non-Negotiable

- **GCP exclusive:** No data transit through third-party services outside the client's GCP perimeter.
- **Vertex AI exclusive:** No external LLM API calls from production infrastructure.
- **Cloud SQL private IP only:** No public IP exposure. Connectivity via Serverless VPC Access connector.
- **Encryption:** GMEK minimum, CMEK if required by the client.
- **No Owner/Editor roles** on any service account in production.
- **Terraform state** stored in dedicated GCS bucket with versioning, encryption, and restricted access.

---

## Git Workflow — Mandatory

### Branch Strategy

This project uses **GitFlow** branch management:

- **`main`** — Production-ready code. Only receives merges from `develop` via merge requests. **Protected branch:** no direct push, MR required, pipeline must pass, minimum 1 maintainer approval.
- **`develop`** — Integration branch. All feature branches merge here. Must always be in a working state. **Protected branch:** no direct push, MR required, pipeline must pass, minimum 1 approval.
- **`feature/<name>`** — Working branches for each feature or module. Created from `develop`, merged back into `develop`.
- **`fix/<name>`** — Bug fix branches. Created from `develop`, merged back into `develop`.
- **`hotfix/<name>`** — Critical fix branches. Created from `main`, merged into both `main` AND `develop`.

### Branch Initialization

Before any development work, the repository MUST have:
1. `main` branch created and pushed to remote.
2. `develop` branch created from `main` and pushed to remote.
3. A working `feature/<name>` branch created from `develop` for the current task.

### Commit Discipline

- Commit messages in English, imperative mood (e.g., "Add networking module").
- One logical change per commit (one module = one commit).
- Every commit must pass pre-commit checks before being accepted.
- Author: `git config user.name "Armand_isds2021"` and `git config user.email "kouassiarmand.amoussou@gmail.com"`.

### Pre-Commit Checks

Before every commit, the following checks MUST pass:
1. `terraform fmt -check -recursive` — zero formatting changes.
2. `terraform validate` — zero errors in all modified environments.
3. No secrets or credentials detected in staged files.

### Push and Merge Discipline

- Push feature branch to remote after each significant milestone (module completed + verified).
- Merge feature branch into `develop` only via merge request after all verification checks pass (pipeline green, plan reviewed, security scan clean).
- Merge `develop` into `main` only via merge request after full integration validation: dev deployed and tested, rec deployed and tested, all pipeline stages green.
- **Merge order is strict:** `feature/*` → `develop` → `main`. Never skip `develop`. Never push directly to `develop` or `main`.
- Deploy jobs are always manual (even dev). Never auto-apply infrastructure changes.

---

## Forbidden Practices

- No `terraform apply` without prior `terraform plan` review.
- No manual resource creation in GCP Console for managed resources.
- No secrets, API keys, or credentials in any Terraform file or git history.
- No `count` for resource iteration (use `for_each`).
- No inline provider configuration in modules (pass via variables or parent).
- No wildcard IAM bindings (`allUsers`, `allAuthenticatedUsers`) in any environment.
- No hardcoded project IDs, regions, or resource names in modules.
- No commented-out code blocks in delivered files.
- No French language in any project artifact (code, docs, config, commits).

---

## Quality Gates

Before any deliverable is considered complete, verify:

- [ ] `terraform fmt -check -recursive` passes with zero changes.
- [ ] `terraform validate` passes in every environment.
- [ ] `terraform plan` produces expected changes with no unexpected destroys.
- [ ] All modules have complete `README.md` with usage examples.
- [ ] All variables documented with description and type.
- [ ] All outputs documented with description.
- [ ] No secrets or credentials in any file.
- [ ] All resource names use variables (no hardcoded strings).
- [ ] IAM follows least-privilege principle.
- [ ] Deletion protection enabled for stateful resources (Cloud SQL, GCS).
- [ ] Labels applied to all resources.
- [ ] Authorship attributed to Armand Amoussou (Armand_isds2021) in all file headers.

---

## Reference Documents

| Ref | Title | Source |
|-----|-------|--------|
| CDC | Cahier des Charges Deploiement Infra GCP SRI Manitou | `CDC_Deploiement_Infra_GCP_SRI_Manitou.docx` |
| SRI | Supplier Risk Intelligence application repository | `supplier-risk-intelligence/` |
| REF-TF | Terraform MLOps at Scale reference project | `deploying-infrastructure/` |

---

## Working with Claude

- Claude communicates in French during chat but produces all project artifacts in English.
- Claude must read this file at the start of every session.
- Claude must never invent file names, module names, or resource names — always derive from variables and conventions.
- Claude must always verify its work against the Quality Gates above before declaring a task complete.
- When in doubt about client standards (naming, IAM policies, network ranges), Claude must flag the dependency and use configurable variables with placeholder defaults rather than guessing.
