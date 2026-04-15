# MASTER EXECUTION PROMPT — Complete IaC Project Implementation

## PURPOSE

This is a single, self-contained prompt that orchestrates the complete implementation of an Infrastructure as Code project from zero to fully deployed, documented, and version-controlled. Execute this prompt in a single Claude Code session. Claude will analyze, implement, verify, commit, and push — step by step, in order, with explanations throughout.

---

## PHASE 0 — DEEP ANALYSIS AND CONTEXT BUILDING

**Before writing a single line of code, analyze everything.**

### Step 0.1 — Read Project Governance

1. Read `CLAUDE.md` at the project root. Extract and explain to the user:
   - Authorship rules.
   - Technology stack and constraints.
   - Terraform conventions (list each one).
   - Environment list and their purposes.
   - Security requirements.
   - Git workflow and branch strategy.
   - Forbidden practices.
   - Quality gates.

2. Summarize what you understood. Ask for confirmation before proceeding.

### Step 0.2 — Read Requirements Specification

1. Read the requirements specification document (`.docx` file at project root).
2. Extract and explain to the user:
   - Complete list of cloud services to provision, with priority classification.
   - Provisioning order and dependencies (draw the dependency graph).
   - Per-environment sizing table.
   - Security and compliance requirements.
   - Naming conventions (or pending decisions).
   - Acceptance criteria (list every criterion).
   - Risks and blocking prerequisites.

3. Summarize what you understood. Ask for confirmation before proceeding.

### Step 0.3 — Analyze Reference Projects (if available)

1. If the project references existing infrastructure code or templates, read them.
2. Extract applicable patterns, module structures, and best practices.
3. Explain which patterns you will adopt and which you will skip (and why).

### Step 0.4 — Present Implementation Plan

Before any implementation:
1. Present the complete ordered list of steps you will execute (one per module + scaffolding + git + CI/CD + documentation).
2. For each step, state: what will be created, what it depends on, and how you will verify it.
3. Wait for user confirmation before starting.

---

## PHASE 1 — GIT INITIALIZATION AND BRANCH SETUP

### Step 1.1 — Initialize Git and Branches

1. Verify git is initialized. If not, run `git init`.
2. Configure git author:
   - Read the author credentials from `CLAUDE.md` authorship section.
   - Set `git config user.name "Armand_isds2021"` and `git config user.email "kouassiarmand.amoussou@gmail.com"`.
3. Create the initial commit with existing files (CLAUDE.md, README.md, requirements document).
4. Ensure `main` branch exists (rename default branch if needed).
5. Push `main` to remote origin.
6. Create `develop` branch from `main`.
7. Push `develop` to remote origin.
8. Create a feature branch from `develop` named `feature/infrastructure-foundation`.
9. Switch to the feature branch.

**Explain each git command as you run it.**

### Step 1.2 — Verify Branch Structure

Run and display:
```
git branch -a
```
Confirm: `main`, `develop`, and `feature/infrastructure-foundation` all exist.

---

## PHASE 2 — SEQUENTIAL MODULE IMPLEMENTATION

**For EACH module below, follow this exact cycle:**

```
ANALYZE → IMPLEMENT → VERIFY → EXPLAIN → COMMIT
```

1. **ANALYZE:** Explain what you are about to build, why it's needed, and what it depends on.
2. **IMPLEMENT:** Create all files for the module following CLAUDE.md conventions.
3. **VERIFY:** Run `terraform fmt -check` and `terraform validate`. Fix any issues.
4. **EXPLAIN:** Summarize what was created, list all files, describe key design decisions.
5. **COMMIT:** Stage the module files and commit with a descriptive English message.

### Module Execution Order

Execute these in strict order. Never skip a module. Never start the next until the current one is verified and committed.

#### Step 2.1 — Project Scaffolding
- Create directory structure: `modules/`, `environments/`, `docs/`, `scripts/`.
- Create per-environment foundational files: `versions.tf`, `providers.tf`, `variables.tf`, `outputs.tf`, `main.tf`, `terraform.tfvars`.
- Create `.gitignore` for Terraform.
- Create helper scripts (`scripts/validate.sh`, `scripts/plan.sh`, `scripts/apply.sh`, `scripts/destroy.sh`).
- **Verify:** All directories exist, `terraform fmt -check` passes.
- **Commit:** `"Add project scaffolding and directory structure"`

#### Step 2.2 — Remote State Backend
- Create `backend.tf` in each environment with remote state configuration.
- Create bootstrap documentation in `docs/`.
- **Verify:** Backend configuration is syntactically valid.
- **Commit:** `"Add remote state backend configuration"`

#### Step 2.3 — API Activation Module
- Create `modules/project-apis/` with all standard files.
- Wire into every environment's `main.tf`.
- **Verify:** `terraform validate` passes in at least one environment.
- **Commit:** `"Add API activation module"`

#### Step 2.4 — Networking Module
- Create `modules/networking/` (VPC, subnets, connectors, firewall).
- Wire into environments with dependency on API module.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add networking module (VPC, subnets, firewall)"`

#### Step 2.5 — IAM Module
- Create `modules/iam/` (service accounts, role bindings).
- Wire into environments.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add IAM module (service accounts and roles)"`

#### Step 2.6 — Secrets Module
- Create `modules/secrets/` (Secret Manager entries, no values).
- Wire into environments with dependency on IAM.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add secrets management module"`

#### Step 2.7 — Database Module
- Create `modules/database/` (Cloud SQL PostgreSQL, private IP, backups).
- Wire into environments with dependencies on networking, IAM.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add database module (Cloud SQL PostgreSQL)"`

#### Step 2.8 — Storage Module
- Create `modules/storage/` (GCS buckets, lifecycle policies).
- Wire into environments.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add storage module (GCS buckets)"`

#### Step 2.9 — Registry Module
- Create `modules/registry/` (Artifact Registry, cleanup policies).
- Wire into environments.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add container registry module"`

#### Step 2.10 — Compute Module
- Create `modules/compute/` (Cloud Run, VPC connector, secrets injection, SA).
- Wire into environments with ALL upstream dependencies.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add compute module (Cloud Run service)"`

#### Step 2.11 — Scheduler Module
- Create `modules/scheduler/` (Cloud Scheduler, OIDC auth, retry policy).
- Wire into environments with dependency on compute.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add scheduler module (Cloud Scheduler)"`

#### Step 2.12 — Logging Module
- Create `modules/logging/` (sinks, filters, archival).
- Wire into environments.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add logging module (sinks and archival)"`

#### Step 2.13 — Monitoring Module
- Create `modules/monitoring/` (dashboards, alerts, notification channels).
- Wire into environments.
- **Verify:** `terraform validate` passes.
- **Commit:** `"Add monitoring and alerting module"`

---

## PHASE 3 — INTEGRATION AND END-TO-END VALIDATION

### Step 3.1 — Full Integration Check

1. Run `terraform fmt -check -recursive` from project root — must be ZERO changes.
2. Run `terraform validate` in EVERY environment directory — must be ZERO errors.
3. If any check fails: fix, explain what was wrong, re-verify, then commit the fix.

### Step 3.2 — Cross-Environment Consistency

Verify:
- All environments call the same modules (same source paths).
- Only variable values differ between environments.
- Production has the strictest security settings.
- Naming convention is consistently applied.

Explain your findings to the user.

### Step 3.3 — Commit Integration Fixes

If any fixes were needed:
- **Commit:** `"Fix integration issues across environments"`

---

## PHASE 4 — CI/CD PIPELINE, BRANCH PROTECTION, AND MERGE WORKFLOW

### Step 4.1 — Pre-Commit Configuration

1. Create `.pre-commit-config.yaml` with hooks for:
   - terraform fmt, terraform validate, terraform docs
   - gitleaks (secrets detection)
   - trailing whitespace, end-of-file fixer, check-yaml, check-json
   - **no-commit-to-branch** for `main` AND `develop` (prevents accidental direct commits)
2. Document installation in `docs/` or README.
- **Verify:** Configuration file is valid YAML.
- **Commit:** `"Add pre-commit hook configuration"`

### Step 4.2 — Branch Protection Documentation

1. Create `docs/branch-protection-rules.md` with protection settings for:
   - `main`: no direct push, MR required, pipeline must pass, 1 approval, no force push.
   - `develop`: no direct push, MR required, pipeline must pass, 1 approval, no force push.
   - Feature branches: no protection needed, temporary, created from develop.
- **Commit (grouped with 4.3).**

### Step 4.3 — GitLab CI/CD Pipeline

1. Create `.gitlab-ci.yml` with 5 stages: `validate`, `security`, `plan`, `deploy`, `notify`.
2. Every job must have explicit `rules:` (never `only:`/`except:`). Add inline comments explaining WHY each job exists.
3. **Validate stage:** terraform fmt + validate per environment (dev always, rec on develop/main, prd on main only).
4. **Security stage:** gitleaks (hard gate, `allow_failure: false`) + tfsec (soft gate for review).
5. **Plan stage:** generate plan artifacts per environment. Store readable text output for MR review.
6. **Deploy stage:** ALL deploy jobs are `when: manual`. Deploy-dev/rec from `develop` only. Deploy-prd from `main` only.
7. **Notify stage:** pipeline status output (allow_failure: true, never blocks).
8. No credentials in the YAML file — all via GitLab CI/CD masked variables.
- **Verify:** YAML valid, no credentials, jobs match the rules matrix.

### Step 4.4 — Merge Request Workflow and Template

1. Create `.gitlab/merge_request_templates/default.md` with: description, type of change, environments affected, pre-merge checklist (code quality + security + plan review + documentation), plan output summary.
2. Create `docs/merge-request-workflow.md` with:
   - **Merge order:** feature → develop → main (strict, never skip).
   - **MR feature → develop:** 10-step verification flow (push → MR → pipeline → review plan → review security → resolve discussions → approve → merge → post-merge pipeline).
   - **MR develop → main:** 12-step flow (all features merged → deploy dev → deploy rec → smoke test → MR → review prd plan → approve → merge → deploy prd → tag release).
   - **Hotfix workflow:** main → hotfix/* → main + develop.
3. Create `docs/cicd-variables.md` documenting all GitLab CI/CD variables (GCP_SA_KEY, project IDs, state bucket, notification webhook) with masked/protected flags.
- **Commit:** `"Add CI/CD pipeline, branch protections, pre-commit hooks, and merge workflow documentation"`

### Step 4.5 — Update Git Workflow Documentation

1. Update `docs/git-workflow.md` with: branch naming, commit conventions, merge request process, release process, hotfix process, Mermaid diagram.
- **Commit (if separate changes):** `"Update git workflow documentation"`

---

## PHASE 5 — DOCUMENTATION

### Step 5.1 — Architecture Documentation

1. Create `docs/architecture-overview.md` (service diagram, network topology, data flow).
2. Create `docs/provisioning-runbook.md` (bootstrap, deploy, teardown procedures).
3. Create `docs/troubleshooting-guide.md` (common issues).
4. Create `docs/git-workflow.md` (branch strategy, commit conventions, MR process).
- **Commit:** `"Add architecture and operational documentation"`

### Step 5.2 — Update README

1. Update `README.md` with final module list, verified structure, and all sections.
2. Create `CHANGELOG.md` with version 1.0.0.
- **Commit:** `"Update README and add CHANGELOG"`

### Step 5.3 — Module README Audit

1. Verify every module has a `README.md` with: purpose, variables table, outputs table, usage example.
2. Fix any missing or incomplete READMEs.
- **Commit (if changes):** `"Complete module README documentation"`

---

## PHASE 6 — FINAL PUSH AND MERGE

### Step 6.1 — Final Verification Before Push

Run ALL checks one last time:
1. `terraform fmt -check -recursive` — ZERO changes.
2. `terraform validate` in every environment — ZERO errors.
3. `git status` — no untracked files that should be committed.
4. `git log --oneline` — display all commits for review.

Explain the full commit history to the user.

### Step 6.2 — Push Feature Branch

```
git push -u origin feature/infrastructure-foundation
```

### Step 6.3 — Merge to Develop

1. Switch to `develop`:
   ```
   git checkout develop
   ```
2. Merge the feature branch:
   ```
   git merge feature/infrastructure-foundation --no-ff -m "Merge feature/infrastructure-foundation into develop"
   ```
3. Run verification again on `develop`:
   - `terraform fmt -check -recursive`
   - `terraform validate` in every environment.
4. Push:
   ```
   git push origin develop
   ```

### Step 6.4 — Summary Report

Present a final summary:
- Total files created.
- Total modules implemented.
- Total commits.
- Branch status (main, develop, feature).
- List of pending client decisions (if any).
- Next steps for the user.

---

## PHASE 7 — PROJECT TRACKING (.ops/)

### Step 7.1 — Initialize Tracking

1. Verify `.ops/` directory exists with 3 files: `progress-tracker.md`, `interruption-recovery.md`, `STATUS.md`.
2. Read current git state (`git log --oneline`, `git branch -a`).
3. Read file system state (modules, environments, docs).
4. Update ALL 3 `.ops/` files to reflect the actual project state after implementation.

### Step 7.2 — Update Progress Tracker

1. Set global completion percentage based on modules completed vs planned.
2. Update phase progress table — mark each phase with actual status.
3. Update module status table — fill in each module's row based on git evidence.
4. Append session log entry with current date and work summary.
- **Commit:** `"Update project tracking (.ops/)"`

### Step 7.3 — Update Interruption Recovery

1. Set current phase and task to the exact next action.
2. Set branch to current branch name.
3. Set last commit hash.
4. Update blockers list if any.

---

## PHASE 8 — TRELLO BOARD SYNCHRONIZATION

### Step 8.1 — Load Credentials

1. Read `.trello/config.json` for board configuration.
2. Read Trello credentials from the path specified in config (external file, never in repo).
3. Verify API access. If access fails, STOP and report.

### Step 8.2 — Create Board and Lists

1. Create board "infra-sri" in the workspace if it does not exist.
2. Create all 6 lists: Backlog, To Do, Doing, Code Review, Testing, Done.
3. Create all labels from the convention in `config.json`.

### Step 8.3 — Create and Populate Cards

1. For each module in `config.json → modules_to_track`:
   - Create a card using the template in `.trello/TRELLO-SYNC.md`.
   - Place in the correct list based on actual status (from `.ops/STATUS.md` and git evidence).
   - Apply priority label.
   - Add "Definition of Done" checklist.
   - Add all related commit hashes to the card description.

### Step 8.4 — Audit and Report

1. Verify every module has a card.
2. Verify no card is in "Done" without commit proof.
3. Create an audit report card in Done.
4. Update `.ops/` to reflect Trello sync completion.
- **Commit:** `"Add Trello integration and initial board synchronization"`

---

## EXECUTION RULES

1. **Never skip a step.** If a step fails, fix it before moving on.
2. **Explain as you go.** Every step must include a brief explanation of what is happening and why.
3. **Verify before committing.** Every commit must be preceded by successful `terraform fmt` and `terraform validate`.
4. **One module = one commit.** Keep commits atomic and traceable.
5. **English only** in all project files. French only in chat explanations.
6. **No hardcoded values.** All configuration through variables.
7. **Authorship:** Read the author name from `CLAUDE.md` — never invent or change it.
8. **No mention of specific company names** in code or documentation unless explicitly present in the requirements document.
