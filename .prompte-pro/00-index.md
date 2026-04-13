# Implementation Prompts — Step-by-Step Execution Guide

**Author:** Armand Amoussou
**Project:** Infrastructure as Code for Supplier Risk Intelligence (SRI)
**Purpose:** Complete, ordered sequence of prompts for implementing the full IaC project.

---

## Two Execution Modes

### Mode A — SINGLE PROMPT (Recommended)

Use **`MASTER-EXECUTION.md`** to execute the entire project in one Claude Code session.
This prompt orchestrates everything automatically:
1. Deep analysis of `CLAUDE.md` and requirements document.
2. Git initialization with `main` → `develop` → `feature/` branch structure.
3. Sequential module implementation (analyze → implement → verify → explain → commit for each module).
4. End-to-end integration validation.
5. CI/CD pipeline and pre-commit hooks.
6. Documentation and README finalization.
7. Push and merge to `develop`.

**How to use:** Copy the content of `MASTER-EXECUTION.md` into a Claude Code session and let it execute.

### Mode B — STEP-BY-STEP (Granular Control)

Use individual prompts (01 through 16) for fine-grained control over each step.
Execute strictly in numerical order. Each prompt is self-contained.

---

## Execution Rules (Both Modes)

1. **Never skip a step.** Each depends on the completion of all previous steps.
2. **Verify before moving on.** Every step ends with a verification checklist.
3. **One module = one commit.** Atomic, traceable git history.
4. **Branches are mandatory.** Always create `main` + `develop` + `feature/<name>` before any implementation.
5. **No hardcoded values.** All project-specific values come from `CLAUDE.md` and the requirements document.
6. **Authorship.** Always attribute to the author specified in `CLAUDE.md`.

---

## Prompt Sequence (Mode B)

| # | File | Phase | Description |
|---|------|-------|-------------|
| 01 | `01-project-scaffolding.md` | Foundation | Repository structure, Terraform config, git setup |
| 02 | `02-remote-state-backend.md` | Foundation | GCS backend for Terraform state management |
| 03 | `03-api-activation-module.md` | Foundation | GCP API enablement module |
| 04 | `04-networking-module.md` | Foundation | VPC, subnets, connectors, firewall rules |
| 05 | `05-iam-module.md` | Foundation | Service accounts and role bindings |
| 06 | `06-secrets-module.md` | Core | Secret Manager entries and access policies |
| 07 | `07-database-module.md` | Core | Cloud SQL PostgreSQL with private networking |
| 08 | `08-storage-module.md` | Core | GCS buckets with lifecycle policies |
| 09 | `09-registry-module.md` | Core | Artifact Registry for container images |
| 10 | `10-compute-module.md` | Core | Cloud Run service with full integration |
| 11 | `11-scheduler-module.md` | Orchestration | Cloud Scheduler for batch triggers |
| 12 | `12-logging-module.md` | Observability | Log sinks, filters, and archival |
| 13 | `13-monitoring-module.md` | Observability | Dashboards, alerts, notification channels |
| 14 | `14-environment-wiring.md` | Integration | Per-environment root configs + end-to-end validation |
| 15 | `15-documentation-and-readme.md` | Documentation | README, architecture docs, runbooks, CHANGELOG |
| 16 | `16-cicd-pipeline-and-branches.md` | DevOps | GitLab CI/CD pipeline, pre-commit, MR templates |

---

## Git Workflow (Mandatory for Both Modes)

```
main (protected, production-ready)
  └── develop (integration, always working)
        └── feature/<name> (working branch for implementation)
```

**Before ANY implementation work:**
1. Ensure `main` branch exists and is pushed to remote.
2. Create `develop` from `main` and push to remote.
3. Create `feature/<name>` from `develop` and switch to it.

**During implementation:**
- Commit after each module is verified (one module = one commit).
- Commit message format: English, imperative mood, descriptive.

**After all implementation:**
- Push feature branch to remote.
- Merge feature branch into `develop` (no fast-forward).
- Verify `develop` passes all checks.
- Push `develop`.
- Merge `develop` into `main` only after full integration validation.

---

## Post-Completion

After all prompts (or the master prompt) are executed:
- Run a full `terraform plan` in the dev environment to validate end-to-end.
- Review all generated documentation for completeness.
- Verify CI/CD pipeline configuration is ready.
- All branches pushed and synchronized with remote.
