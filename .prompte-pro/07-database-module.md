# Prompt 07 — Database Module (Cloud SQL PostgreSQL)

## Objective

Create a reusable Terraform module that provisions a managed PostgreSQL database instance with private networking, automated backups, encryption, and secure access. This is one of the most critical modules — data integrity and security are paramount.

## Context

You are continuing work on an IaC project. Prompts 01 through 06 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for database conventions and security requirements.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Database engine and minimum version.
   - Instance tier (CPU, RAM) per environment.
   - Storage type, size, and auto-expansion settings.
   - High availability requirements per environment.
   - Backup configuration (retention, PITR).
   - Network connectivity requirements (private IP, authorized networks).
   - Database flags (custom PostgreSQL settings).
   - The database name, user, and how credentials are managed.
3. Verify that the networking module (Prompt 04) outputs the VPC and subnet IDs.
4. Verify that the IAM module (Prompt 05) outputs the service account emails that need Cloud SQL Client role.
5. Verify that the secrets module (Prompt 06) includes entries for database credentials.

## Instructions

### Step 1 — Design the Database Configuration

From the requirements document, define:
- Instance configuration per environment (tier, storage, HA, backups).
- Network connectivity: private IP via VPC peering or Serverless VPC Access.
- Database flags (e.g., `log_min_duration_statement`, `max_connections`).
- Maintenance window preferences.
- Deletion protection settings.

### Step 2 — Implement the Module

In the database module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID, region.
   - Instance name (derived from naming convention variables).
   - Database engine version.
   - Instance tier (machine type).
   - Storage configuration (type, size, auto-resize, auto-resize limit).
   - HA configuration (availability type: ZONAL or REGIONAL).
   - Backup configuration (enabled, start time, retention days, PITR enabled, transaction log retention).
   - Network configuration (private network self-link, authorized networks list).
   - Database flags as a map (flag name -> value).
   - Database name, user name (NOT the password — that goes in Secret Manager).
   - Deletion protection (boolean, default true).
   - Maintenance window (day, hour, update track).
   - Labels.

2. **`main.tf`** — Define resources:
   - Database instance with:
     - Private IP configuration (ip_configuration with private_network, no public IP).
     - SSL enforcement (require_ssl = true).
     - Backup configuration with PITR.
     - Database flags via dynamic block.
     - Deletion protection enabled.
     - Maintenance window.
     - Labels.
   - Database resource (the actual database within the instance).
   - Database user resource (user creation — password managed externally via Secret Manager).
   - Private VPC peering or service networking connection if required.

3. **`outputs.tf`** — Export:
   - Instance connection name (needed by compute module for Cloud SQL proxy).
   - Instance private IP address.
   - Database name.
   - User name.

4. **`versions.tf`** and **`README.md`** — Standard documentation with architecture diagram showing the private network path from compute to database.

### Step 3 — Wire Into Environments

For each environment directory:
1. Add a module call that depends on networking, IAM, and API modules.
2. Pass environment-specific values:
   - Development: minimal tier, ZONAL HA, shorter backup retention.
   - Recette (staging): production-equivalent tier for realistic testing.
   - Production: full tier, REGIONAL HA (if required), maximum backup retention.
3. Pass the VPC self-link from the networking module output.

### Step 4 — Document Connection Path

In `docs/`, document:
1. How the application connects to the database (private IP path).
2. How to connect for manual administration (Cloud SQL Auth Proxy or IAM-based authentication).
3. How to perform migrations (Alembic or equivalent, run from within the VPC).
4. Backup and restore procedure.
5. Disaster recovery plan.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Instance uses private IP only (no public IP assigned).
- [ ] SSL is required for all connections.
- [ ] Deletion protection is enabled by default.
- [ ] Automated backups are configured with PITR enabled.
- [ ] Database flags are configurable via variables (not hardcoded).
- [ ] No database password appears in any Terraform file.
- [ ] Instance tier varies by environment (minimal for dev, full for prod).
- [ ] Module depends on networking, IAM, and API modules.
- [ ] Outputs include connection name and private IP (needed by compute module).
- [ ] Connection documentation exists in `docs/`.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add database module (Cloud SQL PostgreSQL)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT assign a public IP to the database instance — private IP only.
- Do NOT store the database password in Terraform (use Secret Manager).
- Do NOT disable deletion protection (default must be true).
- Do NOT hardcode the instance tier — it must vary by environment via variables.
- Do NOT forget to document the connection path — operators need this for troubleshooting.
- Do NOT use `count` — use `for_each` if creating multiple databases or users.
