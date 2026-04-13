# Prompt 05 — IAM Module (Service Accounts and Role Bindings)

## Objective

Create a reusable Terraform module that provisions all service accounts and their IAM role bindings following the principle of least privilege. Service accounts must exist before any resource that references them.

## Context

You are continuing work on an IaC project. Prompts 01 through 04 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for IAM conventions and security requirements.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - The complete list of service accounts to create.
   - The exact roles required by each service account.
   - Any explicit prohibitions (e.g., no Owner/Editor roles in production).
3. Verify that the IAM API is included in the API activation module (Prompt 03).

## Instructions

### Step 1 — Map Service Accounts to Roles

From the requirements document, create a complete mapping:
- Each service account: its purpose, the cloud service it serves, and the exact IAM roles it needs.
- Verify that no service account has overly broad roles (Owner, Editor) — the requirements should explicitly forbid this.
- Identify if any service account needs to impersonate another or needs token-creation permissions.

### Step 2 — Implement the Module

In the IAM module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID.
   - A map of service accounts, where each entry includes: account ID, display name, description, and a list of roles.
   - Organization prefix and project prefix for naming.
   - Environment name.
   - Standard labels (for documentation purposes, as SA do not carry labels directly).

2. **`main.tf`** — Define resources:
   - Service account resources using `for_each`.
   - IAM member bindings using `google_project_iam_member` (ADDITIVE binding — never `google_project_iam_binding`).
   - Nested `for_each` pattern: for each service account, bind each role. Use `locals` to flatten the SA-role combinations into a single iterable map.

3. **`outputs.tf`** — Export:
   - Service account emails (as a map: SA key -> email).
   - Service account IDs.
   - Service account names.

4. **`versions.tf`** and **`README.md`** — Standard documentation.

### Step 3 — Wire Into Environments

For each environment directory:
1. Add a module call that depends on the API activation module (not on networking — IAM has no network dependency).
2. Define the service account map in `terraform.tfvars` with environment-appropriate roles.
3. Ensure production service accounts have the strictest role set.

### Step 4 — Cross-Reference with Downstream Modules

Document which downstream modules will consume which service account outputs. This is critical for wiring:
- Compute service -> needs the application SA email.
- CI/CD -> needs the deployment SA email.
- Scheduler -> needs the scheduler SA email.
- Each downstream module will reference `module.iam.service_account_emails["<key>"]`.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Uses `google_project_iam_member` (additive) — NOT `google_project_iam_binding`.
- [ ] All service accounts from the requirements are defined.
- [ ] No service account has Owner or Editor role.
- [ ] `for_each` is used for both service accounts and role bindings.
- [ ] Outputs include service account emails as a map (critical for downstream modules).
- [ ] Module is wired into all environments.
- [ ] Production roles are the strictest subset.
- [ ] Cross-reference table documenting which SA is used by which downstream module exists in README.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add IAM module (service accounts and roles)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT use `google_project_iam_binding` — it is destructive and overwrites existing bindings.
- Do NOT assign Owner or Editor roles to any service account.
- Do NOT create service account keys unless explicitly required (prefer Workload Identity or OIDC).
- Do NOT hardcode role names in the module — pass them as variables.
- Do NOT forget to output SA emails — every downstream module needs them.
