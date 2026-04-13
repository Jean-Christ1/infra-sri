# Prompt 08 — Object Storage Module (Cloud Storage Buckets)

## Objective

Create a reusable Terraform module that provisions object storage buckets with appropriate lifecycle policies, access controls, and storage classes. Each bucket serves a specific purpose (raw data, artifacts, log archives) with different retention and cost profiles.

## Context

You are continuing work on an IaC project. Prompts 01 through 07 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for storage conventions.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - List of buckets to create with their purposes.
   - Storage class per bucket (Standard, Nearline, Coldline, Archive).
   - Retention/lifecycle policies per bucket.
   - Access control requirements.
3. Verify that the IAM module (Prompt 05) exports service account emails that need storage access.

## Instructions

### Step 1 — Map Buckets and Policies

From the requirements document, define for each bucket:
- Purpose and naming convention.
- Storage class.
- Lifecycle rules (age-based deletion, class transition).
- Versioning requirements.
- Access control (which SAs can read, write, or admin).
- Location (same region as other resources, or multi-region for durability).

### Step 2 — Implement the Module

In the storage module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID, region.
   - A map of bucket definitions, each including: name suffix, storage class, location, versioning enabled, lifecycle rules (as a list of objects with age and action), uniform bucket-level access flag.
   - IAM bindings per bucket.
   - Labels.
   - Force destroy flag (default: false — safety against accidental data loss).

2. **`main.tf`** — Define resources:
   - Bucket resources using `for_each`.
   - Dynamic blocks for lifecycle rules (each bucket can have different rules).
   - Versioning configuration.
   - Uniform bucket-level access (recommended for consistency).
   - Encryption configuration (default or customer-managed keys).
   - IAM member bindings per bucket.
   - Labels on every bucket.

3. **`outputs.tf`** — Export:
   - Bucket names (as a map).
   - Bucket URLs (as a map).
   - Bucket self-links.

4. **`versions.tf`** and **`README.md`** — Standard documentation.

### Step 3 — Wire Into Environments

For each environment:
1. Add a module call depending on API and IAM modules.
2. Pass bucket definitions with environment-specific naming (via convention variables).
3. Development may use shorter retention periods and Standard class everywhere.
4. Production uses the full lifecycle policies from the requirements.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] All buckets from requirements are defined.
- [ ] Lifecycle rules match requirements (retention periods, storage class transitions).
- [ ] Versioning is enabled where required.
- [ ] Uniform bucket-level access is enabled.
- [ ] `force_destroy` defaults to false (safety).
- [ ] IAM bindings follow least-privilege.
- [ ] Labels applied to all buckets.
- [ ] `for_each` used throughout (no `count`).
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add storage module (GCS buckets)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT set `force_destroy = true` by default — this deletes all objects on bucket destruction.
- Do NOT hardcode bucket names — derive from naming convention variables.
- Do NOT create buckets without lifecycle policies — unbounded storage costs grow silently.
- Do NOT use legacy ACLs — use uniform bucket-level access.
