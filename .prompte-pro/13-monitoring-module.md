# Prompt 13 — Monitoring and Alerting Module

## Objective

Create a reusable Terraform module that provisions monitoring dashboards, alert policies, and notification channels. This module enables operational visibility and automated incident detection for the deployed infrastructure.

## Context

You are continuing work on an IaC project. Prompts 01 through 12 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for monitoring requirements.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Which metrics to monitor (service latency, error rates, database connections, scheduler failures).
   - Alert thresholds and severity levels.
   - Notification channels (email, webhook, chat integration).
   - Dashboard requirements.
3. Verify that the Monitoring API is in the API activation module.
4. Verify that compute, database, and scheduler modules are deployed (their metrics will be monitored).

## Instructions

### Step 1 — Define Monitoring Strategy

From the requirements:
- Key metrics per service (compute: request latency, error rate, instance count; database: CPU, connections, storage; scheduler: success/failure rate).
- Alert conditions (threshold values, duration, comparison).
- Notification routing (who gets alerted for what).
- Dashboard layout (operational overview).

### Step 2 — Implement the Module

In the monitoring module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID.
   - Notification channel definitions: type (email, webhook, Slack), configuration (address/URL).
   - Alert policy definitions as a map: display name, conditions (filter, threshold, duration, comparison), notification channel references, severity.
   - Uptime check definitions (optional): URL, check interval, timeout, expected response code.
   - Labels.

2. **`main.tf`** — Define resources:
   - Notification channels using `for_each`.
   - Alert policies using `for_each` with dynamic condition blocks.
   - Uptime checks (optional) using `for_each`.
   - Dashboard resources (optional — can be complex; consider JSON template approach).

3. **`outputs.tf`** — Export:
   - Notification channel IDs.
   - Alert policy IDs and names.
   - Uptime check IDs.

4. **`versions.tf`** and **`README.md`** — Standard documentation with runbook references.

### Step 3 — Wire Into Environments

For each environment:
1. Add a module call depending on API module and (softly) on compute, database, scheduler modules.
2. Production: full alerting with all channels and strict thresholds.
3. Development: minimal alerting (avoid noise), email-only notifications.
4. Recette: production-equivalent alerting for validation.

### Step 4 — Create Runbook References

In `docs/`, for each alert policy, document:
- What the alert means.
- Likely root causes.
- First response steps.
- Escalation path.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] At least one notification channel is configured.
- [ ] Alert policies cover critical metrics (service availability, error rate, database health).
- [ ] Alert thresholds are configurable via variables (not hardcoded).
- [ ] Production has stricter alerting than development.
- [ ] Runbook references exist for each alert.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add monitoring and alerting module"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT create alerts without notification channels — unrouted alerts are invisible.
- Do NOT set alert thresholds too low in development — this causes alert fatigue.
- Do NOT hardcode notification email addresses — use variables.
- Do NOT skip runbook documentation — alerts without response procedures are useless.
