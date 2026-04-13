# Prompt 03 — Cloud API Activation Module

## Objective

Create a reusable Terraform module that activates all required cloud platform APIs. API activation is a prerequisite for creating any resource and must be the first module applied in every environment.

## Context

You are continuing work on an IaC project. Prompts 01 and 02 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for conventions and module structure standards.
2. Read the requirements specification document (`.docx` at project root) to extract the complete list of APIs to activate, with their priority classification (mandatory, recommended, optional).
3. Verify that the module directory created in Prompt 01 exists for this module.

## Instructions

### Step 1 — Extract API List from Requirements

From the requirements document, build the complete list of cloud APIs to activate. Classify each API by priority:
- **Mandatory:** Required for the application to function.
- **Recommended:** Strongly advised for production readiness.
- **Optional:** Useful but not required for MVP.

### Step 2 — Implement the Module

In the corresponding module directory, create the standard module files:

1. **`variables.tf`** — Define inputs:
   - Project ID (string, required).
   - A map or list of APIs to enable, with each entry including the API identifier and an optional flag to disable individual APIs.
   - A flag to control whether API disabling on destroy is allowed (default: false for safety).

2. **`main.tf`** — Define the API activation resources:
   - Use `for_each` to iterate over the API list.
   - Include a `disable_on_destroy` parameter controlled by the input variable.
   - Include a `disable_dependent_services` parameter (default: false for safety).

3. **`outputs.tf`** — Export:
   - The list of activated APIs.
   - A map of API identifiers to their enabled status.

4. **`versions.tf`** — Provider and Terraform version constraints matching the project standard.

5. **`README.md`** — Module documentation including:
   - Purpose and description.
   - Input variables table.
   - Output values table.
   - Usage example showing how to call this module from an environment root.
   - Notes on API activation timing (some APIs take minutes to become fully active).

### Step 3 — Wire Into Environments

For each environment directory:
1. Add a module call in `main.tf` that references this module.
2. Pass the project ID and the appropriate API list for that environment (all mandatory APIs in all environments; optional APIs may differ).
3. Ensure this module has no dependencies (it runs first).

### Step 4 — Handle API Activation Delay

Some cloud APIs take several minutes to become fully active after enablement. Address this by:
- Adding a `time_sleep` resource or a `depends_on` chain so that subsequent modules wait for API activation to complete.
- Documenting this behavior in the module README.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] The module contains: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`.
- [ ] All APIs listed in the requirements document are included.
- [ ] `for_each` is used (not `count`).
- [ ] All variables have `description` and `type`.
- [ ] All outputs have `description`.
- [ ] The module is wired into every environment's `main.tf`.
- [ ] `disable_on_destroy` defaults to `false` (safety).
- [ ] `terraform fmt -check` passes on all module files.
- [ ] `terraform validate` passes in at least one environment directory.
- [ ] README includes a usage example.
- [ ] Authorship attributed correctly in file headers.
- [ ] All content is in English.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add API activation module"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT hardcode the API list inside the module — it must come from variables.
- Do NOT set `disable_on_destroy = true` by default (this can break dependent resources).
- Do NOT skip optional APIs without documenting why they are excluded from a given environment.
- Do NOT forget the API activation delay handling — this causes failures in downstream modules.
