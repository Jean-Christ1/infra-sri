# Prompt 10 — Compute Module (Cloud Run Service)

## Objective

Create a reusable Terraform module that provisions the serverless compute service for running the application container. This is the central integration point — it connects to the database, secrets, registry, networking, and storage modules.

## Context

You are continuing work on an IaC project. Prompts 01 through 09 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for compute conventions.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Compute service configuration (memory, CPU, timeout, concurrency, scaling).
   - Container image source (from Artifact Registry).
   - Environment variables the application expects.
   - Secret references (which secrets to inject as env vars or volumes).
   - Network connectivity (VPC connector for private database access).
   - Ingress settings (internal only, or external with authentication).
   - Health check configuration.
3. Verify outputs from ALL previous modules — this module consumes them:
   - Networking: VPC connector ID.
   - IAM: Application SA email.
   - Secrets: Secret resource names.
   - Database: Connection name, private IP.
   - Registry: Repository URL.
   - Storage: Bucket names.

## Instructions

### Step 1 — Map Dependencies

Build a dependency map showing what this module needs from each upstream module:
- From networking: VPC connector name/ID for private access.
- From IAM: Service account email to run the container under.
- From secrets: Secret resource names for runtime injection.
- From database: Connection name for Cloud SQL proxy, or private IP for direct connection.
- From registry: Image URL pattern.
- From storage: Bucket names for any runtime storage paths.

### Step 2 — Implement the Module

In the compute module directory, create:

1. **`variables.tf`** — Define inputs:
   - Project ID, region.
   - Service name (derived from naming convention).
   - Container image URL (constructed from registry output + image tag).
   - Resource limits: memory, CPU.
   - Timeout (request timeout in seconds).
   - Concurrency (max concurrent requests per instance).
   - Scaling: min instances (0 for scale-to-zero), max instances.
   - Service account email (from IAM module).
   - VPC connector name (from networking module).
   - VPC egress setting (all-traffic or private-ranges-only).
   - Ingress setting (all, internal, internal-and-cloud-load-balancing).
   - Environment variables as a map (name -> value for non-sensitive config).
   - Secret environment variables as a map (name -> secret reference for sensitive config).
   - Database connection name (for annotation or env var).
   - Labels.

2. **`main.tf`** — Define resources:
   - Cloud Run service with:
     - Container specification (image, ports, resources, env vars).
     - Secret references via `for_each` dynamic blocks (injected as env vars from Secret Manager).
     - Non-sensitive env vars via dynamic block.
     - VPC Access connector annotation for private networking.
     - Service account.
     - Scaling configuration (min/max instances).
     - Concurrency and timeout.
     - Ingress settings.
     - Labels.
   - Cloud Run IAM member for invoker access (if the service needs to be called by scheduler or other services).

3. **`outputs.tf`** — Export:
   - Service URL (the HTTP endpoint).
   - Service name.
   - Service status.
   - Latest revision name.

4. **`versions.tf`** and **`README.md`** — Standard documentation with architecture diagram showing all integrations.

### Step 3 — Wire Into Environments

For each environment:
1. Add a module call that depends on ALL upstream modules (networking, IAM, secrets, database, registry, storage, API).
2. Pass environment-specific sizing:
   - Development: minimal resources, scale-to-zero, longer timeout for debugging.
   - Production: full resources, min instances >= 1 for low latency, strict timeout.
3. Pass the appropriate container image tag (e.g., `latest` for dev, specific version for prod).
4. Pass all secret references from the secrets module output.
5. Pass non-sensitive environment variables (log level, environment name, etc.).

### Step 4 — Document the Deployment Flow

In `docs/`, document:
1. How a new application version is deployed (push image, update Terraform, apply).
2. How to roll back to a previous version.
3. How to verify the service is healthy after deployment.
4. Troubleshooting: how to check logs, inspect revisions, diagnose startup failures.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files.
- [ ] Container receives ALL required environment variables (non-sensitive and secret-based).
- [ ] VPC connector is configured for private database access.
- [ ] Service account is the application SA (not default compute SA).
- [ ] Scaling configuration matches requirements per environment.
- [ ] Ingress settings match security requirements (internal-only for production if specified).
- [ ] Service URL is exported (needed by scheduler module).
- [ ] Module has explicit `depends_on` for all upstream modules.
- [ ] No secrets appear as plaintext env vars — all sensitive config via Secret Manager references.
- [ ] Deployment flow is documented.
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add compute module (Cloud Run service)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT inject secrets as plaintext environment variables — always reference Secret Manager.
- Do NOT use the default compute service account — use the dedicated application SA.
- Do NOT forget the VPC connector — without it, the service cannot reach the private database.
- Do NOT hardcode the container image tag — it must be a variable for version management.
- Do NOT skip the deployment documentation — operators need to know the release process.
