# Prompt 02 — Remote State Backend Configuration

## Objective

Configure a secure, versioned remote state backend for Terraform so that infrastructure state is stored centrally, supports team collaboration, and provides audit trail and disaster recovery capabilities.

## Context

You are continuing work on an IaC project. The project scaffolding (Prompt 01) is complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` to confirm the state backend requirements.
2. Read the requirements specification document (`.docx` at project root) to understand security and compliance constraints for state storage.
3. Verify that the directory structure from Prompt 01 exists and is correct.

## Instructions

### Step 1 — Design the State Backend

Based on the project documentation, determine:
- Which cloud storage service to use for state (as specified in `CLAUDE.md`).
- How to isolate state per environment (workspaces vs. separate backends vs. prefix paths).
- What security measures are required (encryption, versioning, access control).
- What locking mechanism to use for concurrent access protection.

### Step 2 — Create the State Backend Module (if applicable)

If the project requires provisioning the state backend itself through Terraform (bootstrap pattern):

1. Create a dedicated directory (e.g., `bootstrap/` or as documented) for the state backend resources.
2. Define the storage resource with:
   - Versioning enabled.
   - Encryption enabled (server-side encryption at minimum).
   - Access restricted to the CI/CD service account and authorized human operators only.
   - Lifecycle rules to prevent accidental deletion.
3. Define IAM or access policy resources to restrict who can read/write the state.
4. Include clear documentation explaining the bootstrap process (this module is applied locally first, then all subsequent modules use it as backend).

### Step 3 — Configure Backend in Each Environment

For each environment directory:

1. Create or update `backend.tf` with:
   - Backend type matching the cloud provider's storage service.
   - Bucket/container name as a variable or convention-derived value.
   - State file path/prefix that includes the environment name for isolation.
   - Encryption configuration enabled.
2. Ensure that each environment's state is stored in a **separate path** within the backend — environments must never share state files.

### Step 4 — Document the Bootstrap Procedure

Create a document in the `docs/` directory that explains:
1. Prerequisites (cloud account, permissions needed).
2. How to initialize the state backend for the first time (bootstrap).
3. How to migrate existing local state to the remote backend.
4. How to recover state if the backend is corrupted or deleted.
5. Access control: who can read/write state and how to grant/revoke access.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Every environment directory has a `backend.tf` file.
- [ ] State paths are unique per environment (no overlap possible).
- [ ] Encryption is enabled for state storage.
- [ ] Versioning is enabled for state storage.
- [ ] Access to state is restricted (no public access).
- [ ] A bootstrap document exists in `docs/` explaining the setup procedure.
- [ ] No secrets or credentials are hardcoded in any backend configuration.
- [ ] `terraform init` can be run in each environment directory without errors (if backend resources already exist) or the bootstrap procedure is clearly documented.
- [ ] All file headers include proper authorship attribution.
- [ ] All content is in English.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add remote state backend configuration"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT store the state locally — local state does not support collaboration or auditability.
- Do NOT use the same state file path for multiple environments.
- Do NOT include credentials in `backend.tf` — use environment-based authentication.
- Do NOT skip the bootstrap documentation — future operators need to understand this.
