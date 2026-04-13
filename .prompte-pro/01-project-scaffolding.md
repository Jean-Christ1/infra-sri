# Prompt 01 — Project Scaffolding and Terraform Configuration

## Objective

Set up the complete directory structure and foundational Terraform configuration files for the IaC project. This prompt establishes the skeleton that all subsequent modules will populate.

## Context

You are working on an Infrastructure as Code project that provisions cloud resources for an application. Before reading this prompt, you MUST read the project's `CLAUDE.md` file at the repository root to understand all conventions, constraints, and authorship rules. You MUST also read the requirements specification document (the `.docx` file at the repository root) to understand what services and environments are required.

## Instructions

### Step 1 — Analyze Requirements

1. Read the `CLAUDE.md` file at the project root. Extract the following:
   - Required project structure (directories, file organization).
   - Terraform version constraints and provider requirements.
   - Environment list (names and purposes).
   - Naming conventions and label standards.
   - Authorship rules.

2. Read the requirements specification document (`.docx` at project root). Extract:
   - Complete list of cloud services to provision.
   - Provisioning order and dependencies between services.
   - Environment sizing (per environment).
   - Security requirements.

### Step 2 — Create Directory Structure

Create the following directory hierarchy based on what you extracted from the project documentation:

- A `modules/` directory with one subdirectory per cloud service to provision (as listed in the requirements). Each module subdirectory must be empty for now — subsequent prompts will populate them.
- An `environments/` directory with one subdirectory per environment (as listed in the requirements).
- A `docs/` directory for architecture documentation.
- A `scripts/` directory for helper automation scripts.

Do NOT invent module names or environment names. Use exactly what the project documentation specifies.

### Step 3 — Create Foundational Terraform Files

For each environment directory, create:

1. **`versions.tf`** — Terraform block with:
   - `required_version` constraint matching the project's Terraform version requirement.
   - `required_providers` block for the cloud provider with version constraints from `CLAUDE.md`.

2. **`providers.tf`** — Provider configuration with:
   - Region as a variable (not hardcoded).
   - Project ID as a variable (not hardcoded).
   - No credentials in the file (use environment-based authentication).

3. **`variables.tf`** — Declare variables for:
   - Project ID (string, required, documented).
   - Region (string, with default from requirements, documented).
   - Environment name (string, required, documented, with validation restricting to allowed values).
   - Organization prefix (string, for naming convention, documented).
   - Project prefix (string, for naming convention, documented).

4. **`outputs.tf`** — Empty file with a header comment explaining it will be populated as modules are added.

5. **`main.tf`** — Empty file with a header comment explaining it will contain module calls.

6. **`terraform.tfvars`** — Pre-filled with environment-specific values derived from the requirements document. Use placeholder values where client-provided data is pending (mark clearly with comments).

### Step 4 — Create Helper Scripts

Create the following scripts in the `scripts/` directory:

1. **A validation script** that runs `terraform fmt -check -recursive` and `terraform validate` across all environments.
2. **A plan script** that accepts an environment name as argument and runs `terraform plan` in the corresponding environment directory.
3. **An apply script** that accepts an environment name as argument, runs plan first, asks for confirmation, then applies.
4. **A destroy script** with double-confirmation safety for teardown.

All scripts must:
- Be written for POSIX shell (sh/bash).
- Accept the environment name as a required positional argument.
- Validate that the environment directory exists before proceeding.
- Exit with meaningful error codes and messages.
- Include a file header with authorship attribution.

### Step 5 — Create .gitignore

Create a `.gitignore` file appropriate for Terraform projects:
- Ignore Terraform state files, plan files, provider plugins, and lock files generated locally.
- Ignore IDE-specific directories.
- Ignore any `.env` or credential files.
- Do NOT ignore `terraform.tfvars` (these are committed for reproducibility — secrets go in the secrets manager, not in tfvars).

### Step 6 — Create .pre-commit-config.yaml (Optional)

If the project uses pre-commit hooks, create a configuration that enforces:
- `terraform fmt` on every commit.
- `terraform validate` on every commit.
- No secrets in committed files (using a secrets detection tool).

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Directory structure matches exactly what the project documentation specifies.
- [ ] Every environment directory contains: `versions.tf`, `providers.tf`, `variables.tf`, `outputs.tf`, `main.tf`, `terraform.tfvars`.
- [ ] No hardcoded project IDs, regions, or resource names anywhere.
- [ ] All variables have `description` and `type` defined.
- [ ] Provider version constraints match `CLAUDE.md` requirements.
- [ ] `.gitignore` is present and correct for Terraform.
- [ ] Helper scripts are executable and accept environment name argument.
- [ ] Authorship is attributed to the correct person in all file headers.
- [ ] All content is in English (no French in any project file).
- [ ] Running `terraform fmt -check -recursive` from the project root produces zero changes.

## Git Operations

### Before Starting (if not already done)

1. Initialize git if needed: `git init`.
2. Configure author from `CLAUDE.md` authorship rules: `git config user.name "<author>"` and `git config user.email "<email>"`.
3. Create initial commit with governance files (CLAUDE.md, README.md, requirements document).
4. Ensure `main` branch exists. Create and push `develop` from `main`.
5. Create `feature/infrastructure-foundation` from `develop`. Switch to it.

### After Verification Passes

1. Stage all new files created in this prompt.
2. Commit: `git commit -m "Add project scaffolding and directory structure"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT create actual resource definitions (modules are empty at this stage).
- Do NOT hardcode any project ID, region, CIDR range, or resource name.
- Do NOT include any secret, API key, or credential in any file.
- Do NOT skip the requirements analysis step — the project documentation is the source of truth.
- Do NOT invent environment names or module names not specified in the project documentation.
