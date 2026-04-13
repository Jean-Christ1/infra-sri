# Prompt 16 — CI/CD Pipeline and Branch Management

## Objective

Set up the complete CI/CD pipeline for the Terraform IaC project and establish the definitive branch management strategy. This includes the GitLab CI/CD configuration, pre-commit hooks, branch protection rules, and the merge request workflow.

## Context

You are continuing work on an IaC project. Prompts 01 through 15 are complete — all modules are implemented, wired, validated, and documented. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for the Git workflow section and CI/CD requirements.
2. Verify that all branches (`main`, `develop`, current feature branch) exist and are properly configured.
3. Verify that all modules pass `terraform validate` and `terraform fmt -check`.

## Instructions

### Step 1 — Verify Branch Structure

Confirm the following branches exist on the remote:
- `main` — protected, production-ready.
- `develop` — integration branch, receives all feature merges.
- Current feature branch — where all implementation work has been done.

If any branch is missing, create it following this sequence:
1. Ensure `main` exists (it should be the default branch from init).
2. Create `develop` from `main` and push to remote.
3. Verify the current feature branch was created from `develop`.

### Step 2 — Create Pre-Commit Hook Configuration

Create a `.pre-commit-config.yaml` at the project root with hooks that enforce:

1. **Terraform formatting** — `terraform fmt` check on all `.tf` files.
2. **Terraform validation** — `terraform validate` on modified environments.
3. **Secrets detection** — scan for accidentally committed secrets, API keys, passwords (using a tool like `detect-secrets`, `gitleaks`, or `trufflehog`).
4. **File hygiene** — trailing whitespace removal, end-of-file newline, no large binary files.
5. **Commit message format** — enforce English, imperative mood, conventional format.

Document the installation procedure for pre-commit hooks in `docs/` or README.

### Step 3 — Create GitLab CI/CD Pipeline

Create `.gitlab-ci.yml` at the project root with the following stages:

1. **`validate` stage:**
   - Job: `terraform-fmt` — runs `terraform fmt -check -recursive`.
   - Job: `terraform-validate` — runs `terraform init -backend=false` + `terraform validate` in each environment directory.
   - Trigger: Every push, every merge request.

2. **`security` stage:**
   - Job: `secrets-scan` — scans for leaked credentials in code.
   - Job: `tfsec` or `checkov` — static analysis of Terraform code for security misconfigurations.
   - Trigger: Every push, every merge request.

3. **`plan` stage:**
   - Job: `terraform-plan-dev` — generates plan for dev environment.
   - Job: `terraform-plan-rec` — generates plan for rec environment (only on `develop` or MR to `develop`).
   - Job: `terraform-plan-prd` — generates plan for prd environment (only on `main` or MR to `main`).
   - Each job stores the plan as an artifact for review.
   - Trigger: Merge requests and protected branches.

4. **`apply` stage:**
   - Job: `terraform-apply-dev` — applies to dev (automatic on `develop` branch push).
   - Job: `terraform-apply-rec` — applies to rec (manual trigger, requires approval).
   - Job: `terraform-apply-prd` — applies to prd (manual trigger, requires double approval).
   - Trigger: Protected branches only, with manual gates for rec and prd.

5. **`notify` stage (optional):**
   - Job: sends deployment status notification (webhook, email, or chat).

### Pipeline Rules Matrix

| Event | validate | security | plan | apply |
|-------|----------|----------|------|-------|
| Feature branch push | fmt + validate | secrets | dev only | — |
| MR to `develop` | fmt + validate | full | dev + rec | — |
| `develop` push | fmt + validate | full | dev + rec | dev (auto) |
| MR to `main` | fmt + validate | full | all envs | — |
| `main` push | fmt + validate | full | all envs | rec (manual), prd (manual) |

### Step 4 — Configure CI/CD Variables

Document which CI/CD variables must be configured in GitLab project settings:
- Cloud provider credentials (service account key or OIDC).
- Terraform state backend credentials.
- Environment-specific project IDs.
- Notification endpoints.

**CRITICAL:** No credential values in the pipeline file — all via GitLab CI/CD masked variables.

### Step 5 — Create Merge Request Templates

Create `.gitlab/merge_request_templates/default.md` with:
- Description section.
- Checklist: `terraform fmt`, `terraform validate`, `terraform plan` reviewed, no secrets, documentation updated.
- Reviewer assignment guidance.

### Step 6 — Document the Complete Git Workflow

Create or update `docs/git-workflow.md` with:
1. Branch naming conventions (`feature/`, `fix/`, `docs/`).
2. Commit message conventions (imperative English, max 72 chars subject).
3. Merge request process (create MR, review plan output, approve, merge).
4. Release process (develop → main merge, tag version).
5. Hotfix process (branch from main, fix, merge to both main and develop).
6. Diagram showing the complete flow.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Branches `main` and `develop` exist on remote.
- [ ] `.pre-commit-config.yaml` exists with fmt, validate, and secrets checks.
- [ ] `.gitlab-ci.yml` exists with validate, security, plan, apply, notify stages.
- [ ] Pipeline rules match the matrix above (correct triggers per branch).
- [ ] No credentials in `.gitlab-ci.yml` (all via CI/CD variables).
- [ ] Merge request template exists.
- [ ] Git workflow documentation exists in `docs/`.
- [ ] Pre-commit hooks installation is documented.
- [ ] `terraform fmt -check -recursive` passes.
- [ ] Authorship and language rules respected.

## Git Operations — Final Push and Merge

### This is the LAST prompt. Complete the full git workflow:

1. Stage all new files (`.pre-commit-config.yaml`, `.gitlab-ci.yml`, MR template, docs).
2. Commit: `git commit -m "Add CI/CD pipeline, pre-commit hooks, and git workflow documentation"`.
3. Run final verification:
   ```
   terraform fmt -check -recursive
   terraform validate  # in every environment
   git log --oneline   # review full commit history
   ```
4. Push feature branch:
   ```
   git push -u origin feature/infrastructure-foundation
   ```
5. Merge into `develop`:
   ```
   git checkout develop
   git merge feature/infrastructure-foundation --no-ff -m "Merge feature/infrastructure-foundation into develop"
   ```
6. Verify `develop`:
   ```
   terraform fmt -check -recursive
   terraform validate  # in every environment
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

---

## What NOT To Do

- Do NOT put any credential or secret in `.gitlab-ci.yml`.
- Do NOT allow direct pushes to `main` — all changes go through merge requests.
- Do NOT make `terraform apply` automatic for production — always require manual approval.
- Do NOT skip the security scanning stage — it catches misconfigurations before deployment.
- Do NOT forget to document the CI/CD variable setup — the pipeline won't run without them.
