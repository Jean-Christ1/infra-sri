# Prompt 09 — Container Registry Module (Artifact Registry)

## Objective

Create a reusable Terraform module that provisions a container image registry for storing Docker images used by the compute service. Includes cleanup policies to control storage costs.

## Context

You are continuing work on an IaC project. Prompts 01 through 08 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for registry conventions.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Registry format (Docker, Maven, Python, etc.).
   - Cleanup/retention policy (how many images to keep).
   - Region placement.
   - Access control (which SAs can push/pull images).
3. Verify that the Artifact Registry API is in the API activation module.
4. Verify that the IAM module exports the deployment SA email (needs writer access) and the application SA email (needs reader access).

## Instructions

### Step 1 — Define Registry Configuration

From the requirements:
- Format (typically Docker for container images).
- Region (same as compute service).
- Cleanup policy: keep N most recent images, delete older ones.
- Immutable tags (recommended for production traceability).
- Vulnerability scanning (if available and recommended).

### Step 2 — Implement the Module

In the registry module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID, region.
   - Repository ID (derived from naming convention).
   - Format (string, default "DOCKER").
   - Description.
   - Cleanup policies (as a list: keep count, tag patterns, age-based deletion).
   - IAM bindings (reader/writer members).
   - Labels.

2. **`main.tf`** — Define resources:
   - Artifact Registry repository with format, description, and cleanup policies.
   - IAM member bindings: writer for CI/CD SA, reader for application SA.

3. **`outputs.tf`** — Export:
   - Repository ID and name.
   - Repository URL (full path for docker push/pull commands).

4. **`versions.tf`** and **`README.md`** — Standard documentation with example docker push/pull commands.

### Step 3 — Wire Into Environments

For each environment:
1. Add a module call depending on API and IAM modules.
2. Same registry may be shared across environments or one per environment (follow requirements).
3. Pass appropriate IAM bindings.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Registry format matches requirements.
- [ ] Cleanup policy is configured to control storage costs.
- [ ] IAM: CI/CD SA has writer access, application SA has reader access.
- [ ] Output includes the full repository URL for docker commands.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add container registry module"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT create the registry without a cleanup policy — unlimited images grow costs.
- Do NOT grant writer access to the application SA (it only needs to pull images).
- Do NOT hardcode the repository URL — derive from outputs.
