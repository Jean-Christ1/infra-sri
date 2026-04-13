# Prompt 12 — Logging Module (Sinks, Filters, Archival)

## Objective

Create a reusable Terraform module that configures centralized log management: log sinks for routing, inclusion/exclusion filters, and long-term archival to object storage. Proper logging is essential for troubleshooting, compliance auditing, and security monitoring.

## Context

You are continuing work on an IaC project. Prompts 01 through 11 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for logging requirements.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Log retention periods per log type (application logs, audit logs, access logs).
   - Archive requirements (which bucket, storage class, retention).
   - Specific log filters needed.
3. Verify that the storage module (Prompt 08) created the log archive bucket.
4. Verify that the Logging API is in the API activation module.

## Instructions

### Step 1 — Define Logging Strategy

From the requirements:
- Which log types to route (application, audit, access).
- Retention periods per type.
- Archive destination (GCS bucket from storage module).
- Filter patterns to include/exclude specific log entries.
- Whether to create custom log-based metrics.

### Step 2 — Implement the Module

In the logging module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID.
   - Log sink definitions as a map: name, filter, destination (bucket URL or BigQuery dataset), retention days, disabled flag.
   - Log exclusion filters as a list.
   - Archive bucket URL (from storage module output).
   - Labels.

2. **`main.tf`** — Define resources:
   - Log sinks using `for_each` (each sink routes matching logs to a destination).
   - Log exclusions (to reduce noise and costs).
   - IAM binding granting the sink writer SA permission to write to the destination.
   - Log bucket configuration (for custom retention settings).

3. **`outputs.tf`** — Export:
   - Sink names and IDs.
   - Sink writer identities (needed for IAM on destination resources).

4. **`versions.tf`** and **`README.md`** — Standard documentation.

### Step 3 — Wire Into Environments

For each environment:
1. Add a module call depending on API and storage modules.
2. Pass the archive bucket URL from the storage module output.
3. Production: longer retention, stricter filters.
4. Development: shorter retention, more verbose logging.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Log sinks route to the correct destinations.
- [ ] Sink writer SA has write permission on the destination.
- [ ] Retention periods match requirements.
- [ ] Exclusion filters reduce noise without hiding important logs.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add logging module (sinks and archival)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT create sinks without granting the writer SA permission — logs will be silently dropped.
- Do NOT set retention too short for audit logs — compliance may require years of retention.
- Do NOT exclude security-related logs (authentication failures, permission denials).
