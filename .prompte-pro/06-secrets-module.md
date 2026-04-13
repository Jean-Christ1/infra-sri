# Prompt 06 — Secrets Management Module

## Objective

Create a reusable Terraform module that provisions secret entries in the cloud secrets manager. Secrets are created as empty entries (structure only) — actual secret values are populated manually or via CI/CD, never stored in Terraform.

## Context

You are continuing work on an IaC project. Prompts 01 through 05 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for security requirements.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - The complete list of secrets to create (names and purposes).
   - Access control: which service accounts need access to which secrets.
3. Verify that the Secrets Manager API is in the API activation module (Prompt 03).
4. Verify that the IAM module (Prompt 05) exports the service account emails needed for secret access policies.

## Instructions

### Step 1 — Map Secrets and Access Policies

From the requirements document:
- List all secret entries with their identifiers and descriptions.
- For each secret, identify which service account(s) need read access (Secret Accessor role).
- Identify if any secrets need write access from CI/CD service accounts.
- Confirm that no secret value will be stored in Terraform files or state.

### Step 2 — Implement the Module

In the secrets module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID.
   - A map of secrets, where each entry includes: secret ID, description, and replication policy (automatic vs. user-managed with specific regions).
   - A map of IAM access bindings: which members (SA emails) get which role on which secret.
   - Labels.

2. **`main.tf`** — Define resources:
   - Secret resources using `for_each` — create the secret entry (structure) only, with NO secret version (no actual value).
   - IAM member bindings per secret using `for_each` — grant Secret Accessor role to the appropriate service accounts.
   - Replication configuration (automatic replication by default, configurable for compliance).

3. **`outputs.tf`** — Export:
   - Secret IDs (as a map).
   - Secret resource names (as a map) — needed by compute modules to reference secrets.

4. **`versions.tf`** and **`README.md`** — Standard documentation, with explicit note that **Terraform does NOT manage secret values** — only the secret structure and access policies.

### Step 3 — Wire Into Environments

For each environment directory:
1. Add a module call that depends on the API and IAM modules.
2. Pass the secret definitions and the SA emails from the IAM module outputs.
3. Use the same secret names across environments but with environment-prefixed IDs (derived from naming convention variables).

### Step 4 — Document Secret Population Procedure

Create a section in `docs/` (or update existing) explaining:
1. How to populate secret values after Terraform provisioning (via CLI, Console, or CI/CD).
2. How to rotate secrets.
3. Which secrets are required before the application can start vs. which can be populated later.
4. Emergency procedure for compromised secrets.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Secrets are created as entries ONLY — no secret versions with actual values.
- [ ] No secret value, API key, or credential appears anywhere in Terraform files.
- [ ] IAM bindings grant least-privilege access (Secret Accessor only where needed).
- [ ] `for_each` is used for all iterations.
- [ ] Outputs include secret resource names (needed by compute module for runtime secret injection).
- [ ] Module depends on API and IAM modules.
- [ ] Secret population procedure is documented.
- [ ] All secrets from the requirements document are included.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add secrets management module"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT put any actual secret value in Terraform code, tfvars, or state.
- Do NOT grant overly broad access to secrets — each SA gets access only to the secrets it needs.
- Do NOT use `google_secret_manager_secret_version` with plaintext — Terraform state would contain the secret.
- Do NOT skip the documentation of the secret population procedure.
