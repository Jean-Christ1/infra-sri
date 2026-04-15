# Prompt 16 — CI/CD Pipeline, Branch Protection, and Merge Workflow

## Objective

Set up a production-grade GitLab CI/CD pipeline for the Terraform IaC project following enterprise best practices. This includes: pipeline stages with proper job dependencies, branch protection for both `main` AND `develop`, merge request workflows with mandatory verification gates, pre-commit hooks, and complete documentation. The pipeline must be functional, readable, and maintainable by any DevOps engineer joining the project.

---

## Context

You are continuing work on an IaC project. Prompts 01 through 15 are complete — all modules are implemented, wired, validated, and documented. Before executing this prompt, you MUST:

1. Read the project's `CLAUDE.md` for the Git workflow section and CI/CD requirements.
2. Verify that all branches (`main`, `develop`, current feature branch) exist and are properly configured.
3. Verify that all modules pass `terraform validate` and `terraform fmt -check`.

---

## Instructions

### Step 1 — Verify and Finalize Branch Structure

Confirm the following branches exist on the remote:

- `main` — protected, production-ready, receives merges from `develop` only.
- `develop` — protected, integration branch, receives merges from feature branches only.
- Current feature branch — where all implementation work has been done.

If any branch is missing, create it following this sequence:
1. Ensure `main` exists (it should be the default branch from init).
2. Create `develop` from `main` and push to remote.
3. Verify the current feature branch was created from `develop`.

---

### Step 2 — Define Branch Protection Rules

Create documentation file `docs/branch-protection-rules.md` that specifies the protection rules to configure in GitLab UI. These rules ensure pipeline integrity.

#### `main` Branch Protection

| Setting | Value |
|---------|-------|
| Allowed to push | No one (zero direct pushes) |
| Allowed to merge | Maintainers only |
| Require merge request | Yes |
| Require pipeline success | Yes |
| Require all discussions resolved | Yes |
| Require approval | Minimum 1 approver |
| Allow force push | No |
| Protect branch from deletion | Yes |

#### `develop` Branch Protection

| Setting | Value |
|---------|-------|
| Allowed to push | No one (zero direct pushes) |
| Allowed to merge | Developers and Maintainers |
| Require merge request | Yes |
| Require pipeline success | Yes |
| Require all discussions resolved | Yes |
| Require approval | Minimum 1 approver (can be self for solo dev) |
| Allow force push | No |
| Protect branch from deletion | Yes |

#### Feature Branches (`feature/*`, `fix/*`, `hotfix/*`, `docs/*`)

| Setting | Value |
|---------|-------|
| Push allowed | Branch owner |
| No protection needed | Feature branches are temporary |
| Naming convention | `feature/<module-or-task>`, `fix/<issue>`, `hotfix/<critical-fix>`, `docs/<topic>` |
| Created from | `develop` (always) |
| Merged into | `develop` (always, except hotfix → both `main` and `develop`) |

---

### Step 3 — Create Pre-Commit Hook Configuration

Create `.pre-commit-config.yaml` at the project root:

```yaml
repos:
  # Terraform formatting
  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.88.0  # Pin to a specific version
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
        args:
          - --hook-config=--retry-once-with-cleanup=true
      - id: terraform_docs
        args:
          - --hook-config=--add-to-existing-file=true

  # Secrets detection
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.0  # Pin to a specific version
    hooks:
      - id: gitleaks

  # File hygiene
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
      - id: trailing-whitespace
        args: [--markdown-linebreak-ext=md]
      - id: end-of-file-fixer
      - id: check-merge-conflict
      - id: check-yaml
        args: [--allow-multiple-documents]
      - id: check-json
      - id: no-commit-to-branch
        args: [--branch, main, --branch, develop]
```

**Key point:** The `no-commit-to-branch` hook prevents accidental direct commits to `main` and `develop` locally, before the push even happens.

Document the installation procedure:

```bash
# Install pre-commit (one-time)
pip install pre-commit

# Install hooks in the repository (one-time per clone)
pre-commit install

# Run manually on all files (optional, for first-time validation)
pre-commit run --all-files
```

---

### Step 4 — Create GitLab CI/CD Pipeline

Create `.gitlab-ci.yml` at the project root. The pipeline must be:
- **Readable:** Clear stage names, descriptive job names, inline comments explaining WHY.
- **Functional:** Every job must produce useful output (not just pass silently).
- **Safe:** No `terraform apply` without explicit manual approval for rec/prd.
- **Efficient:** Use caching and artifacts to avoid redundant work.

#### Pipeline Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  validate    │ ──→ │  security   │ ──→ │    plan     │ ──→ │   deploy    │ ──→ │   notify    │
│             │     │             │     │             │     │             │     │             │
│ • fmt       │     │ • gitleaks  │     │ • plan-dev  │     │ • apply-dev │     │ • status    │
│ • validate  │     │ • tfsec     │     │ • plan-rec  │     │ • apply-rec │     │ • report    │
│ • lint      │     │             │     │ • plan-prd  │     │ • apply-prd │     │             │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
```

#### Pipeline Content

The `.gitlab-ci.yml` must include the following elements. Write the complete file with inline comments.

##### Global Configuration

```yaml
# =============================================================================
# GLOBAL CONFIGURATION
# =============================================================================

default:
  image: hashicorp/terraform:1.5
  before_script:
    - terraform --version
  tags:
    - docker

variables:
  TF_IN_AUTOMATION: "true"
  TF_INPUT: "false"
  TF_CLI_ARGS: "-no-color"
  # Environment-specific variables are set in GitLab CI/CD Settings → Variables
  # GCP_PROJECT_ID_DEV, GCP_PROJECT_ID_REC, GCP_PROJECT_ID_PRD
  # GCP_SA_KEY (service account JSON, masked + protected)

stages:
  - validate
  - security
  - plan
  - deploy
  - notify

# =============================================================================
# REUSABLE TEMPLATES
# =============================================================================

# Template for Terraform init (used by all plan/deploy jobs)
.terraform_init: &terraform_init
  - cd environments/${ENVIRONMENT}
  - terraform init -backend=true -reconfigure

# Cache Terraform plugins to avoid re-downloading
cache:
  key: terraform-plugins-${CI_COMMIT_REF_SLUG}
  paths:
    - environments/**/.terraform/
    - environments/**/.terraform.lock.hcl
```

##### Stage 1 — Validate

```yaml
# =============================================================================
# STAGE 1: VALIDATE
# Purpose: Catch formatting and syntax errors early, on every push
# =============================================================================

terraform-fmt:
  stage: validate
  script:
    - terraform fmt -check -recursive -diff
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH
  allow_failure: false
  # WHY: Enforces consistent code style. Fails fast before heavier checks.

terraform-validate-dev:
  stage: validate
  script:
    - cd environments/dev
    - terraform init -backend=false
    - terraform validate
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH
  allow_failure: false

terraform-validate-rec:
  stage: validate
  script:
    - cd environments/rec
    - terraform init -backend=false
    - terraform validate
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == "develop"
    - if: $CI_COMMIT_BRANCH == "main"
  allow_failure: false

terraform-validate-prd:
  stage: validate
  script:
    - cd environments/prd
    - terraform init -backend=false
    - terraform validate
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      if: $CI_MERGE_REQUEST_TARGET_BRANCH_NAME == "main"
    - if: $CI_COMMIT_BRANCH == "main"
  allow_failure: false
```

##### Stage 2 — Security

```yaml
# =============================================================================
# STAGE 2: SECURITY
# Purpose: Detect leaked secrets and Terraform security misconfigurations
# =============================================================================

secrets-scan:
  stage: security
  image: zricethezav/gitleaks:latest
  script:
    - gitleaks detect --source . --verbose --report-format sarif --report-path gitleaks-report.sarif
  artifacts:
    paths:
      - gitleaks-report.sarif
    when: always
    expire_in: 30 days
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH
  allow_failure: false
  # WHY: Prevents credentials from reaching the remote. Mandatory on every push.

tfsec-scan:
  stage: security
  image: aquasec/tfsec:latest
  script:
    - tfsec . --format sarif --out tfsec-report.sarif --soft-fail
  artifacts:
    paths:
      - tfsec-report.sarif
    when: always
    expire_in: 30 days
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == "develop"
    - if: $CI_COMMIT_BRANCH == "main"
  allow_failure: true
  # WHY: Catches security misconfigurations (open firewall, missing encryption).
  # allow_failure: true because some findings may be intentional, reviewed in MR.
```

##### Stage 3 — Plan

```yaml
# =============================================================================
# STAGE 3: PLAN
# Purpose: Generate execution plans for review before any infrastructure change
# =============================================================================

terraform-plan-dev:
  stage: plan
  script:
    - *terraform_init
    - terraform plan -out=plan-dev.tfplan
    - terraform show -no-color plan-dev.tfplan > plan-dev-readable.txt
  variables:
    ENVIRONMENT: dev
  artifacts:
    paths:
      - environments/dev/plan-dev.tfplan
      - environments/dev/plan-dev-readable.txt
    expire_in: 7 days
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == "develop"
  # WHY: dev plan runs on every MR and on develop pushes.
  # The readable text artifact is visible in the MR for review.

terraform-plan-rec:
  stage: plan
  script:
    - *terraform_init
    - terraform plan -out=plan-rec.tfplan
    - terraform show -no-color plan-rec.tfplan > plan-rec-readable.txt
  variables:
    ENVIRONMENT: rec
  artifacts:
    paths:
      - environments/rec/plan-rec.tfplan
      - environments/rec/plan-rec-readable.txt
    expire_in: 7 days
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      if: $CI_MERGE_REQUEST_TARGET_BRANCH_NAME == "develop"
    - if: $CI_COMMIT_BRANCH == "develop"
  # WHY: rec plan runs only when merging into develop or pushing to develop.

terraform-plan-prd:
  stage: plan
  script:
    - *terraform_init
    - terraform plan -out=plan-prd.tfplan
    - terraform show -no-color plan-prd.tfplan > plan-prd-readable.txt
  variables:
    ENVIRONMENT: prd
  artifacts:
    paths:
      - environments/prd/plan-prd.tfplan
      - environments/prd/plan-prd-readable.txt
    expire_in: 7 days
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      if: $CI_MERGE_REQUEST_TARGET_BRANCH_NAME == "main"
    - if: $CI_COMMIT_BRANCH == "main"
  # WHY: prd plan runs only on MR to main or push to main. Most restrictive.
```

##### Stage 4 — Deploy

```yaml
# =============================================================================
# STAGE 4: DEPLOY
# Purpose: Apply Terraform changes to infrastructure
# CRITICAL: rec and prd ALWAYS require manual approval
# =============================================================================

terraform-apply-dev:
  stage: deploy
  script:
    - *terraform_init
    - terraform apply -auto-approve plan-dev.tfplan
  variables:
    ENVIRONMENT: dev
  dependencies:
    - terraform-plan-dev
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"
      when: manual
  environment:
    name: dev
    action: start
  # WHY: dev apply is manual but accessible to developers.
  # Only runs from develop branch (never from feature branches).

terraform-apply-rec:
  stage: deploy
  script:
    - *terraform_init
    - terraform apply -auto-approve plan-rec.tfplan
  variables:
    ENVIRONMENT: rec
  dependencies:
    - terraform-plan-rec
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"
      when: manual
  environment:
    name: rec
    action: start
  # WHY: rec apply requires manual trigger. Only from develop branch.
  # Approval must be done after reviewing the plan artifact.

terraform-apply-prd:
  stage: deploy
  script:
    - *terraform_init
    - terraform apply -auto-approve plan-prd.tfplan
  variables:
    ENVIRONMENT: prd
  dependencies:
    - terraform-plan-prd
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual
  environment:
    name: prd
    action: start
  # WHY: prd apply requires manual trigger. Only from main branch.
  # This is the highest-risk operation. Review plan artifact thoroughly.
```

##### Stage 5 — Notify

```yaml
# =============================================================================
# STAGE 5: NOTIFY
# Purpose: Inform team of deployment outcomes
# =============================================================================

deployment-status:
  stage: notify
  image: curlimages/curl:latest
  script:
    - |
      echo "Pipeline: ${CI_PIPELINE_URL}"
      echo "Branch: ${CI_COMMIT_BRANCH}"
      echo "Status: ${CI_JOB_STATUS}"
      echo "Commit: ${CI_COMMIT_SHORT_SHA} - ${CI_COMMIT_MESSAGE}"
    # Uncomment and configure when webhook/notification endpoint is available:
    # - |
    #   curl -X POST "${NOTIFICATION_WEBHOOK_URL}" \
    #     -H "Content-Type: application/json" \
    #     -d "{\"project\":\"infra-sri\",\"branch\":\"${CI_COMMIT_BRANCH}\",\"status\":\"${CI_JOB_STATUS}\",\"pipeline\":\"${CI_PIPELINE_URL}\"}"
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"
      when: always
    - if: $CI_COMMIT_BRANCH == "main"
      when: always
  allow_failure: true
  # WHY: Notification failures should never block the pipeline.
```

#### Pipeline Rules Matrix (Reference)

This matrix defines which jobs run based on the trigger event:

| Event | validate | security | plan | deploy | notify |
|-------|----------|----------|------|--------|--------|
| Feature branch push | fmt + validate-dev | secrets | — | — | — |
| MR to `develop` | fmt + validate-dev/rec | secrets + tfsec | dev + rec | — | — |
| `develop` push (after merge) | fmt + validate-dev/rec | secrets + tfsec | dev + rec | dev (manual), rec (manual) | yes |
| MR to `main` | fmt + validate-all | secrets + tfsec | all envs | — | — |
| `main` push (after merge) | fmt + validate-all | secrets + tfsec | all envs | prd (manual) | yes |

---

### Step 5 — Define Merge Request Workflow

The merge order and verification steps are critical for pipeline integrity. Document this in `docs/merge-request-workflow.md`.

#### Merge Order (Strict)

```
feature/* ──→ develop ──→ main
   │              │           │
   │              │           └── Production release (manual deploy prd)
   │              └── Integration validation (auto pipeline, manual deploy dev/rec)
   └── Development work (pipeline validates on push)
```

#### MR: Feature → Develop

| Step | Action | Verification |
|------|--------|-------------|
| 1 | Developer pushes feature branch | Pipeline runs: validate + security |
| 2 | Developer creates MR to `develop` | Pipeline runs: validate + security + plan (dev + rec) |
| 3 | Reviewer checks plan artifact | `plan-dev-readable.txt` shows expected changes, no unexpected destroys |
| 4 | Reviewer checks security report | `tfsec-report.sarif` reviewed, no critical findings |
| 5 | Reviewer checks secrets scan | `gitleaks-report.sarif` is clean |
| 6 | All discussions resolved | No open threads |
| 7 | Pipeline passes (green) | All required jobs succeeded |
| 8 | Reviewer approves | Minimum 1 approval |
| 9 | Merge (no fast-forward) | GitLab creates merge commit with reference |
| 10 | Post-merge pipeline on develop | validate + security + plan + deploy (manual gates) |

#### MR: Develop → Main

| Step | Action | Verification |
|------|--------|-------------|
| 1 | All feature work merged to develop | develop branch is stable |
| 2 | Manual deploy dev from develop pipeline | `terraform apply dev` succeeds |
| 3 | Manual deploy rec from develop pipeline | `terraform apply rec` succeeds |
| 4 | Smoke test rec environment | Infrastructure is functional |
| 5 | Create MR from develop to main | Pipeline runs: validate (all) + security + plan (all) |
| 6 | Review prd plan artifact | `plan-prd-readable.txt` shows expected changes |
| 7 | Pipeline passes (green) | All required jobs succeeded |
| 8 | Maintainer approves | Minimum 1 maintainer approval |
| 9 | Merge (no fast-forward) | GitLab creates merge commit |
| 10 | Post-merge pipeline on main | validate + security + plan + deploy-prd (manual) |
| 11 | Manual deploy prd from main pipeline | `terraform apply prd` with full attention |
| 12 | Tag release version | `git tag -a v1.x.0 -m "Release v1.x.0"` |

#### Hotfix Workflow

```
main ──→ hotfix/<name> ──→ main (via MR with emergency approval)
                       ──→ develop (via MR or cherry-pick to keep in sync)
```

Hotfixes skip the develop → main flow but MUST still pass all pipeline stages.

---

### Step 6 — Configure CI/CD Variables Documentation

Create `docs/cicd-variables.md` documenting ALL variables that must be set in GitLab → Settings → CI/CD → Variables:

| Variable | Scope | Masked | Protected | Description |
|----------|-------|--------|-----------|-------------|
| `GCP_SA_KEY` | All | Yes | Yes | GCP service account key JSON for Terraform authentication |
| `GCP_PROJECT_ID_DEV` | dev | No | No | GCP project ID for the dev environment |
| `GCP_PROJECT_ID_REC` | rec | No | Yes | GCP project ID for the rec environment |
| `GCP_PROJECT_ID_PRD` | prd | No | Yes | GCP project ID for the prd environment |
| `TF_STATE_BUCKET` | All | No | No | GCS bucket name for Terraform remote state |
| `NOTIFICATION_WEBHOOK_URL` | All | Yes | No | Webhook URL for deployment notifications (optional) |

**Rules for CI/CD variables:**
- `Masked` = value never appears in job logs.
- `Protected` = variable only available on protected branches (`main`, `develop`).
- GCP credentials: use `GCP_SA_KEY` with OIDC federation when possible (preferred over long-lived keys).
- No credential values EVER in `.gitlab-ci.yml` — all via CI/CD variables.

---

### Step 7 — Create Merge Request Template

Create `.gitlab/merge_request_templates/default.md`:

```markdown
## Description

<!-- What does this MR do? Which modules are affected? -->

## Type of Change

- [ ] New module
- [ ] Module modification
- [ ] Bug fix
- [ ] Documentation
- [ ] CI/CD pipeline
- [ ] Refactoring (no functional change)

## Environments Affected

- [ ] dev
- [ ] rec
- [ ] prd

## Pre-Merge Checklist

### Code Quality
- [ ] `terraform fmt -check -recursive` passes (zero changes)
- [ ] `terraform validate` passes in all affected environments
- [ ] No hardcoded values (all configuration via variables)
- [ ] Variable descriptions and types are documented
- [ ] Module README is updated

### Security
- [ ] No secrets or credentials in code
- [ ] Gitleaks scan passes (zero findings)
- [ ] tfsec scan reviewed (no critical/high unaddressed)
- [ ] IAM follows least-privilege principle

### Plan Review
- [ ] `terraform plan` artifact reviewed
- [ ] No unexpected resource destroys
- [ ] No unexpected resource replacements
- [ ] Resource names follow naming convention
- [ ] Labels applied to all new resources

### Documentation
- [ ] CHANGELOG.md updated
- [ ] Module README updated (if module changed)
- [ ] Architecture docs updated (if infrastructure pattern changed)

## Plan Output Summary

<!-- Paste key lines from the plan output or link to the pipeline artifact -->

```
Add X, change Y, destroy Z
```

## Related Issues

<!-- Link to GitLab issues if applicable -->
Closes #

## Reviewer Notes

<!-- Anything the reviewer should pay special attention to -->
```

---

### Step 8 — Create Complete Git Workflow Documentation

Create or replace `docs/git-workflow.md` with the full workflow including:

1. **Branch naming conventions** — `feature/<module>`, `fix/<issue>`, `hotfix/<critical>`, `docs/<topic>`, `release/<version>`.
2. **Commit message conventions** — English, imperative mood, max 72 chars subject line, body for context.
3. **Merge request process** — create MR, wait for pipeline, review plan, approve, merge.
4. **Merge order** — feature → develop → main (strict, never skip develop).
5. **Release process** — develop → main merge, tag version, manual deploy prd.
6. **Hotfix process** — branch from main, fix, MR to main AND develop.
7. **Branch protection summary** — reference `docs/branch-protection-rules.md`.

Include a Mermaid diagram:

```mermaid
gitGraph
    commit id: "Initial commit"
    branch develop
    checkout develop
    commit id: "Project scaffolding"
    branch feature/networking
    checkout feature/networking
    commit id: "Add networking module"
    commit id: "Add firewall rules"
    checkout develop
    merge feature/networking id: "MR: networking → develop"
    branch feature/compute
    checkout feature/compute
    commit id: "Add compute module"
    checkout develop
    merge feature/compute id: "MR: compute → develop"
    checkout main
    merge develop id: "MR: develop → main (release v1.0.0)" tag: "v1.0.0"
```

---

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Branches `main` and `develop` exist on remote.
- [ ] `.pre-commit-config.yaml` exists with: fmt, validate, gitleaks, trailing-whitespace, no-commit-to-branch (main + develop).
- [ ] `.gitlab-ci.yml` exists with 5 stages: validate, security, plan, deploy, notify.
- [ ] `.gitlab-ci.yml` is valid YAML (no syntax errors).
- [ ] Pipeline jobs have correct `rules:` — feature branches get minimal pipeline, develop gets more, main gets full.
- [ ] All deploy jobs are `when: manual` (no auto-apply anywhere).
- [ ] Deploy-dev and deploy-rec only run from `develop` branch.
- [ ] Deploy-prd only runs from `main` branch.
- [ ] No credentials in `.gitlab-ci.yml` (all via CI/CD variables).
- [ ] `docs/branch-protection-rules.md` exists with rules for `main` AND `develop`.
- [ ] `docs/merge-request-workflow.md` exists with merge order and verification steps.
- [ ] `docs/cicd-variables.md` exists with all required CI/CD variables.
- [ ] `.gitlab/merge_request_templates/default.md` exists with complete checklist.
- [ ] `docs/git-workflow.md` updated with full workflow, hotfix process, and diagram.
- [ ] `terraform fmt -check -recursive` still passes.
- [ ] Authorship and language rules respected.

---

## Git Operations — Final Push and Merge

### This is the LAST implementation prompt. Complete the full git workflow:

1. Stage all new files:
   ```
   git add .pre-commit-config.yaml .gitlab-ci.yml .gitlab/ docs/branch-protection-rules.md docs/merge-request-workflow.md docs/cicd-variables.md docs/git-workflow.md
   ```
2. Commit:
   ```
   git commit -m "Add CI/CD pipeline, branch protections, pre-commit hooks, and merge workflow documentation"
   ```
3. Run final verification:
   ```
   terraform fmt -check -recursive
   terraform validate  # in every environment directory
   git log --oneline   # review full commit history
   ```
4. Push feature branch:
   ```
   git push -u origin feature/infrastructure-foundation
   ```
5. Merge into `develop` (simulating the MR locally since GitLab may not be configured yet):
   ```
   git checkout develop
   git merge feature/infrastructure-foundation --no-ff -m "Merge feature/infrastructure-foundation into develop — complete infrastructure implementation"
   ```
6. Verify `develop`:
   ```
   terraform fmt -check -recursive
   terraform validate  # in every environment directory
   ```
7. Push `develop`:
   ```
   git push origin develop
   ```
8. Display final status:
   ```
   git branch -a
   git log --oneline --graph --all
   ```
9. Summarize: total files created, total modules, total commits, branch status, pending decisions.

---

## What NOT To Do

- Do NOT put any credential or secret value in `.gitlab-ci.yml` or any committed file.
- Do NOT allow direct pushes to `main` — all changes go through merge requests.
- Do NOT allow direct pushes to `develop` — all changes go through merge requests from feature branches.
- Do NOT make `terraform apply` automatic for ANY environment — always require manual approval (even dev).
- Do NOT skip the security scanning stage — it catches misconfigurations and leaked secrets.
- Do NOT use `only:` / `except:` syntax — use `rules:` (modern GitLab CI/CD).
- Do NOT create jobs without explicit `rules:` — every job must declare when it runs.
- Do NOT use `allow_failure: true` on validate or secrets-scan — those are hard gates.
- Do NOT merge develop → main without first deploying and testing dev and rec.
- Do NOT tag a release without a successful main pipeline.
- Do NOT forget to document the CI/CD variable setup — the pipeline will not run without them.
- Do NOT create a pipeline that is unreadable — add comments explaining WHY each job exists.
