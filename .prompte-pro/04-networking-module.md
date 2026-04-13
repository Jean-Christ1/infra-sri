# Prompt 04 — Networking Module (VPC, Subnets, Connectors, Firewall)

## Objective

Create a reusable Terraform module that provisions the complete network foundation: virtual private cloud, subnets, serverless connectors, and firewall rules. All subsequent modules that require network connectivity depend on this module.

## Context

You are continuing work on an IaC project. Prompts 01 through 03 are complete. Before executing this prompt, you MUST:
1. Read the project's `CLAUDE.md` for networking conventions and security requirements.
2. Read the requirements specification document (`.docx` at project root) to extract:
   - Whether to create a new VPC or use an existing client VPC.
   - Required subnets and their CIDR ranges (or placeholder ranges pending client confirmation).
   - Serverless connector requirements (for private connectivity between serverless services and the VPC).
   - Firewall rules (allowed ports, protocols, source ranges).
   - Any client-specific networking constraints.
3. Verify that the API activation module (Prompt 03) includes all networking-related APIs.

## Instructions

### Step 1 — Analyze Networking Requirements

From the requirements document, determine:
- Is a new VPC required, or does the client provide an existing VPC?
- What subnets are needed and in which regions?
- What is the CIDR allocation strategy?
- Is a serverless VPC Access connector needed (for connecting serverless compute to VPC)?
- What firewall ingress/egress rules are required?
- Are there pending decisions (e.g., VPC ID, CIDR ranges) that require placeholder variables?

**Important:** If the requirements state that the client provides the VPC, the module must accept the VPC ID as an input variable and NOT create a new VPC. Design for both scenarios using conditional creation.

### Step 2 — Implement the Module

In the networking module directory, create:

1. **`variables.tf`** — Define inputs including:
   - Project ID.
   - Region.
   - Whether to create a new VPC or use an existing one (boolean flag).
   - Existing VPC ID/name (for the "use existing" scenario).
   - VPC name and auto-create-subnets flag (for the "create new" scenario).
   - Subnet definitions as a map (name, CIDR, region, private Google access flag).
   - Serverless connector configuration (name, CIDR range, min/max instances).
   - Firewall rules as a list of objects (name, direction, protocol, ports, source/destination ranges, target tags).
   - Standard labels.

2. **`main.tf`** — Define resources:
   - VPC network (conditional on the create-new flag).
   - Subnets (iterated with `for_each`).
   - Serverless VPC Access connector (if required by the project).
   - Firewall rules (iterated with `for_each`, using dynamic blocks for allow/deny rules).
   - Use `locals` for computed values (e.g., the effective VPC ID regardless of create/use-existing scenario).

3. **`outputs.tf`** — Export:
   - VPC ID and self-link.
   - Subnet IDs and self-links (as a map).
   - Serverless connector ID and name.
   - Firewall rule IDs.

4. **`versions.tf`** and **`README.md`** — Standard module documentation.

### Step 3 — Wire Into Environments

For each environment directory:
1. Add a module call that depends on the API activation module.
2. Pass environment-specific values:
   - Development: more permissive firewall rules for debugging.
   - Production: strict firewall rules (no open access, specific source CIDRs only).
3. Mark any pending client decisions with clear comments and placeholder variables.

### Step 4 — Document Pending Decisions

If the requirements document indicates that certain networking details are pending (e.g., client VPC ID, approved CIDR ranges), create a section in `docs/` listing these dependencies with:
- What decision is pending.
- Who is responsible.
- What placeholder value is used in the meantime.
- Impact of the decision on the infrastructure.

## Verification Checklist

Before declaring this prompt complete, verify ALL of the following:

- [ ] Module contains all standard files (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`).
- [ ] VPC creation is conditional (supports both "create new" and "use existing" scenarios).
- [ ] Subnets use `for_each` iteration.
- [ ] Firewall rules use `for_each` with dynamic blocks.
- [ ] Private Google Access is enabled on subnets that need it.
- [ ] Serverless VPC Access connector is configured (if required).
- [ ] No CIDR ranges are hardcoded in the module (all from variables).
- [ ] Development firewall rules are more permissive than production (verified in tfvars).
- [ ] Module is wired into all environment `main.tf` files with `depends_on` the API module.
- [ ] Outputs include all values needed by downstream modules (VPC ID, subnet IDs, connector ID).
- [ ] `terraform fmt -check` and `terraform validate` pass.
- [ ] Pending client decisions are documented.
- [ ] Authorship and language rules respected.

## Git Operations

### After Verification Passes

1. Stage all new and modified files from this prompt.
2. Commit: `git commit -m "Add networking module (VPC, subnets, firewall)"`.
3. Do NOT push yet — continue to next prompt.

---

## What NOT To Do

- Do NOT hardcode any CIDR range, VPC name, or firewall source range in the module.
- Do NOT create a new VPC if the requirements state the client provides one — use conditional logic.
- Do NOT allow `0.0.0.0/0` ingress in production firewall rules.
- Do NOT forget to output the VPC ID and connector ID — downstream modules need them.
- Do NOT skip the documentation of pending networking decisions.
