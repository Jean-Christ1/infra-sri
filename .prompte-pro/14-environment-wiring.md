# Prompt 14 — Environment Wiring and End-to-End Integration

## Objective

Finalize all per-environment root configurations by wiring every module together, setting environment-specific values, and validating the complete infrastructure plan end-to-end. This is the integration prompt — it connects all the pieces built in prompts 03 through 13.

## Context

You are continuing work on an IaC project. Prompts 01 through 13 are complete — all modules are implemented. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for environment specifications and naming conventions.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Per-environment sizing and configuration (CPU, RAM, storage, scaling, retention).
   - Provisioning order (dependency chain between modules).
   - Acceptance criteria per environment.
3. Verify that ALL modules from prompts 03–13 exist and pass `terraform validate` individually.

## Instructions

### Step 1 — Audit Module Outputs and Inputs

For every module, verify:
- All outputs are defined and documented.
- All inputs that reference other module outputs are correctly wired (module.X.output_name).
- No circular dependencies exist.

Build a dependency graph:
```
API Activation → (no deps)
Networking → API Activation
IAM → API Activation
Secrets → API Activation, IAM
Database → API Activation, Networking, IAM
Storage → API Activation, IAM
Registry → API Activation, IAM
Compute → API Activation, Networking, IAM, Secrets, Database, Registry, Storage
Scheduler → API Activation, IAM, Compute
Logging → API Activation, Storage
Monitoring → API Activation
```

### Step 2 — Complete Each Environment's main.tf

For each environment directory, ensure `main.tf` contains ALL module calls in the correct dependency order:

1. Verify that every module call includes:
   - `source` pointing to the correct module path (relative path: `../../modules/<name>`).
   - All required variables passed.
   - Variables referencing other module outputs where appropriate.
   - `depends_on` where implicit dependency detection is insufficient.

2. Verify that `terraform.tfvars` contains all environment-specific values:
   - Use the sizing table from the requirements document.
   - Mark pending values with clear comments (e.g., `# PENDING: Client to provide`).

### Step 3 — Validate Each Environment

For each environment, run:
1. `terraform fmt -check -recursive` — must produce zero changes.
2. `terraform init` (with backend configuration, or `-backend=false` for validation only).
3. `terraform validate` — must pass with zero errors.
4. `terraform plan` (if backend is available) — review the plan for:
   - Expected resource count (all modules should produce resources).
   - No unexpected destroys or replacements.
   - All dependencies resolved correctly.
   - No hardcoded values visible in the plan output.

### Step 4 — Create the Acceptance Criteria Checklist

For each environment, create an acceptance criteria document in `docs/` that maps to the requirements document's acceptance criteria. Each criterion should reference:
- Which Terraform resource satisfies it.
- How to verify it after deployment (command or console check).
- Expected result.

### Step 5 — Cross-Environment Consistency Check

Verify:
- All environments use the same module versions (same source paths).
- Only values differ between environments (not structure).
- Production has the strictest security settings.
- Development has the most relaxed settings (but still secure — no public IPs on databases, etc.).
- Naming convention is consistently applied across all environments.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Every environment's `main.tf` calls ALL modules.
- [ ] Module dependency chain is correct (no circular deps, correct `depends_on`).
- [ ] All module outputs are consumed where needed (no orphaned outputs needed by downstream).
- [ ] `terraform fmt -check -recursive` passes from project root.
- [ ] `terraform validate` passes in EVERY environment directory.
- [ ] `terraform plan` (if possible) shows the expected resource count with no errors.
- [ ] `terraform.tfvars` is complete for each environment with clear comments for pending values.
- [ ] Acceptance criteria document maps each requirement to a verifiable resource.
- [ ] Cross-environment consistency: same structure, only values differ.
- [ ] No hardcoded values visible in any plan output.
- [ ] Authorship and language rules respected in all files.

## Git Operations

### After All Verification Passes

1. Stage all modified files.
2. Commit: `git commit -m "Wire all modules across environments and validate integration"`.
3. Push the feature branch to remote: `git push -u origin feature/infrastructure-foundation`.
4. This is the **integration milestone** — the feature branch should now be mergeable into `develop`.

---

## What NOT To Do

- Do NOT skip any module in any environment (even if optional, include it with a disabled flag).
- Do NOT introduce structural differences between environments — only values should differ.
- Do NOT accept a `terraform plan` that shows unexpected destroys or changes.
- Do NOT skip the cross-environment consistency check — drift between environments causes production incidents.
- Do NOT move to Prompt 15 until `terraform validate` passes in ALL environments.
