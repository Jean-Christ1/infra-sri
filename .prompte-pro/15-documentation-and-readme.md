# Prompt 15 — Documentation, README, and Project Finalization

## Objective

Create comprehensive, professional documentation for the IaC project: the main README, architecture documentation, operational runbooks, and contribution guidelines. This is the final prompt — the project must be fully documented and ready for handover to the client team.

## Context

You are completing an IaC project. Prompts 01 through 14 are complete — all modules are implemented, wired, and validated. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for documentation standards and authorship rules.
2. Read the requirements specification document (`.docx` at project root) for the complete list of services, environments, and acceptance criteria.
3. Verify that `terraform validate` passes in all environments (Prompt 14 confirmation).
4. Review all existing module READMEs to ensure consistency.

## Instructions

### Step 1 — Create the Main README.md

Create or update `README.md` at the project root with the following sections:

1. **Project Title and Badges** — Project name, Terraform version badge, provider version badge.

2. **Overview** — One paragraph describing the project purpose, the application it supports, and the cloud platform used. Reference the requirements specification document.

3. **Architecture** — High-level description of:
   - Module catalog (table: module name, purpose, priority).
   - Environment list (table: name, purpose, sizing summary).
   - Dependency graph (text-based or Mermaid diagram showing module dependencies).
   - Network topology (how compute connects to database via private networking).

4. **Prerequisites** — List everything needed before first deployment:
   - Cloud platform account and project.
   - Terraform version requirement.
   - Required CLI tools.
   - Authentication method (how to authenticate Terraform to the cloud).
   - Bootstrap procedure reference (state backend setup).
   - Pending client decisions (with references to requirements).

5. **Quick Start** — Step-by-step commands for:
   - Cloning the repository.
   - Initializing Terraform.
   - Running plan for an environment.
   - Applying (with safety warnings).

6. **Directory Structure** — Full tree with one-line description per directory/file.

7. **Modules** — Brief table referencing each module's own README for details.

8. **Environments** — Configuration differences between environments.

9. **Security** — Summary of security measures implemented:
   - Private networking.
   - Encryption at rest and in transit.
   - Least-privilege IAM.
   - No secrets in code.
   - Audit logging.

10. **Operations** — References to operational documentation in `docs/`:
    - Deployment procedure.
    - Rollback procedure.
    - Disaster recovery.
    - Secret rotation.
    - Monitoring and alerting.

11. **Contributing** — Guidelines for modifying the infrastructure code:
    - Branch strategy.
    - Code review requirements.
    - Terraform formatting and validation requirements.
    - Testing approach.

12. **Authorship** — Attribution section crediting the author as specified in `CLAUDE.md`.

13. **License** — As appropriate for the project.

### Step 2 — Create Architecture Documentation

In `docs/`, create:

1. **`architecture-overview.md`** — Detailed architecture with:
   - Full service diagram (which GCP services are used and how they interconnect).
   - Data flow (how data moves from external sources through the application to storage and output).
   - Network diagram (VPC, subnets, connectors, firewall rules, private IP paths).
   - Security model (IAM hierarchy, SA roles, encryption layers).

2. **`provisioning-runbook.md`** — Step-by-step operational guide:
   - Bootstrap (first-time state backend setup).
   - Environment provisioning (dev first, then rec, then prd).
   - Post-provisioning verification (acceptance criteria checks).
   - Teardown procedure (safe destruction order).

3. **`troubleshooting-guide.md`** — Common issues and resolutions:
   - Terraform state lock conflicts.
   - API activation delays.
   - Database connectivity failures.
   - Service deployment failures.
   - Scheduler authentication issues.

### Step 3 — Update All Module READMEs

Review every module README for:
- Consistent formatting (same sections in same order).
- Complete variable and output documentation.
- At least one usage example per module.
- Version constraints documented.
- Dependencies on other modules listed.

### Step 4 — Final Quality Review

Perform a comprehensive review:
1. **Spelling and grammar** in all documentation (English only).
2. **Broken references** — verify all cross-references between documents are valid.
3. **Completeness** — every module, variable, output, and environment is documented.
4. **Accuracy** — documentation matches the actual Terraform code.
5. **Authorship** — all documents attribute authorship correctly.

### Step 5 — Generate Changelog

Create a `CHANGELOG.md` at the project root with:
- Version 1.0.0 (initial release).
- List of all modules implemented.
- Known limitations and pending client decisions.
- Planned improvements.

## Verification Checklist

Before declaring this prompt (and the entire project) complete, verify ALL of the following:

- [ ] `README.md` exists at project root with all sections listed above.
- [ ] `docs/architecture-overview.md` exists with service and network diagrams.
- [ ] `docs/provisioning-runbook.md` exists with step-by-step procedures.
- [ ] `docs/troubleshooting-guide.md` exists with common issues.
- [ ] Every module has a `README.md` with consistent formatting.
- [ ] `CHANGELOG.md` exists at project root.
- [ ] All documentation is in English.
- [ ] All documentation attributes authorship to the correct person.
- [ ] No references to internal/confidential systems outside the project scope.
- [ ] All cross-references between documents are valid.
- [ ] `terraform fmt -check -recursive` passes.
- [ ] `terraform validate` passes in all environments.
- [ ] Documentation accurately reflects the implemented code (no stale references).

## Git Operations

### After Verification Passes

1. Stage all new and modified documentation files.
2. Commit: `git commit -m "Add complete project documentation and CHANGELOG"`.
3. Do NOT push yet — continue to Prompt 16 (CI/CD).

---

## What NOT To Do

- Do NOT leave any module without a README.
- Do NOT write documentation in French (the exception is chat only).
- Do NOT include screenshots of cloud console (they become outdated immediately).
- Do NOT skip the final quality review — documentation errors erode trust.
- Do NOT include confidential client information (project IDs, real API keys, internal URLs) in documentation.
- Do NOT claim Claude as the author of any documentation — follow authorship rules strictly.
