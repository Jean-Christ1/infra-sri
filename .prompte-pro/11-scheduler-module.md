# Prompt 11 — Scheduler Module (Cloud Scheduler)

## Objective

Create a reusable Terraform module that provisions a job scheduler to trigger the application's batch processing at defined intervals. The scheduler authenticates to the compute service and supports retry policies.

## Context

You are continuing work on an IaC project. Prompts 01 through 10 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for scheduling conventions.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Scheduling frequency (cron expression) and timezone.
   - Target service URL and HTTP method.
   - Authentication method (OIDC token via service account).
   - Retry policy (max retries, backoff interval).
3. Verify that the compute module (Prompt 10) outputs the service URL.
4. Verify that the IAM module (Prompt 05) exports the scheduler SA email with invoke permissions.

## Instructions

### Step 1 — Define Scheduler Configuration

From the requirements:
- Cron schedule and timezone.
- HTTP target (POST to the compute service endpoint).
- OIDC authentication via the scheduler service account.
- Retry configuration (count, min/max backoff).
- Deadline/timeout for each execution attempt.

### Step 2 — Implement the Module

In the scheduler module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID, region.
   - Job name (derived from naming convention).
   - Description.
   - Schedule (cron expression string).
   - Timezone.
   - HTTP target: URL, method, headers, body (all configurable).
   - OIDC service account email and audience.
   - Retry config: count, min backoff, max backoff.
   - Attempt deadline.
   - Paused flag (boolean, to create the job in paused state if needed).

2. **`main.tf`** — Define resources:
   - Cloud Scheduler job with:
     - Schedule and timezone.
     - HTTP target with OIDC authentication.
     - Retry policy.
     - Attempt deadline.
   - Use dynamic blocks for optional headers and body.

3. **`outputs.tf`** — Export:
   - Job name and ID.
   - Job schedule (for documentation/verification).
   - Job state (enabled/paused).

4. **`versions.tf`** and **`README.md`** — Standard documentation with operational notes.

### Step 3 — Wire Into Environments

For each environment:
1. Add a module call depending on API, IAM, and compute modules.
2. Pass the compute service URL from the compute module output.
3. Pass the scheduler SA email from the IAM module output.
4. Development: may use a less frequent schedule or start paused.
5. Production: use the production schedule from requirements.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Schedule cron expression is configurable (not hardcoded).
- [ ] OIDC authentication is configured with the scheduler SA.
- [ ] Retry policy matches requirements.
- [ ] Target URL comes from the compute module output (not hardcoded).
- [ ] Job can be created in paused state (useful for initial deployment).
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add scheduler module (Cloud Scheduler)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT hardcode the target URL — it comes from the compute module output.
- Do NOT use API key authentication — use OIDC with a dedicated service account.
- Do NOT set unlimited retries — this can cause runaway executions and costs.
- Do NOT forget the timezone — schedule without timezone defaults to UTC which may not match business requirements.
