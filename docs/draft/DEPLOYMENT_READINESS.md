# Deployment Readiness Dossier — infra-sri

**Author:** Armand Amoussou
**Last updated:** 2026-04-14
**Branch:** `fix/develop`

This document answers four operational questions before the first `terraform apply`:

1. What is `bootstrap/` and why does it exist?
2. What does "rec" mean and how does it differ from prd?
3. Are there any remaining blockers in the code?
4. Are all Manitou CDC requirements honoured?

---

## 1. What is `bootstrap/` and why does it exist?

### The chicken-and-egg problem

Terraform stores its **state file** (the source of truth of what has been deployed) in a GCS bucket configured in each environment's `backend.tf`:

```hcl
# environments/dev/backend.tf
terraform {
  backend "gcs" {
    bucket = "man-sri-np-tfstate"
    prefix = "terraform/state/dev"
  }
}
```

When `terraform init` runs, it tries to read from and write to this bucket. **If the bucket does not exist, init fails.** So we cannot use Terraform to create the bucket from the same configuration that uses it as a backend — that would be circular.

### The bootstrap configuration

`bootstrap/` is a standalone Terraform configuration that:

- Uses a **local backend** (state is stored on the operator's machine)
- Creates the two GCS buckets used as remote backends by the real environments
- Enables the `iam.googleapis.com` API on every service project

It is run **once per project** by an operator with sufficient permissions, before anything else.

### What it creates

From [bootstrap/terraform.tfvars](infra-sri/bootstrap/terraform.tfvars):

| Bucket | Project | Used by |
|---|---|---|
| `man-sri-np-tfstate` | `man-prj-sri-np` | dev, rec |
| `man-sri-p-tfstate` | `man-prj-sri-p` | prd |

Both buckets are created in `europe-west1` with versioning on, UBLA on, and public-access prevention enforced ([bootstrap/main.tf:25-48](infra-sri/bootstrap/main.tf#L25-L48)).

### How to run it

```bash
cd bootstrap
terraform init                                           # local backend, no remote state needed
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

**After the buckets exist, `bootstrap/` is effectively frozen.** You do not re-run it unless you need to change backend infrastructure.

---

## 2. What does "rec" mean and how does it differ from prd?

### Naming

`rec` is short for **recette** — the French business term used at Manitou and most European enterprises for what English-speaking teams would call **UAT (User Acceptance Testing)** or **pre-production**. It is the stage where the client functionally validates the application against real-world-shaped data before promoting to production.

This convention is enforced in [CLAUDE.md](infra-sri/CLAUDE.md) and in the [modules/labels/variables.tf](infra-sri/modules/labels/variables.tf#L11) validation:

```hcl
validation {
  condition     = contains(["dev", "rec", "prd"], var.environment)
  error_message = "Environment must be one of: dev, rec, prd."
}
```

### rec and prd are NOT identical

The statement "rec and prd have the same config" is only partially true. They share the same shape (same modules, same wiring) but differ on several parameters that reflect their distinct missions.

| Parameter | rec | prd | Why |
|---|---|---|---|
| `project_id` | `man-prj-sri-np` | `man-prj-sri-p` | rec runs in the non-prod GCP project; prd in the prod project |
| Shared VPC host | `man-host-project-non--3e952e05` | `man-host-project-prod-0cdde83e` | Follows the service project |
| Shared VPC name | `man-spoke-vpc-lz-nonprod-01` | `man-spoke-vpc-lz-prod-01` | Admin-managed |
| Shared subnet | `man-spoke-snet-lz-np-sri-01` | `man-spoke-snet-lz-prod-sri-01` | Admin-managed |
| `connector_cidr` | `10.8.1.0/28` | `10.9.0.0/28` | Isolated ranges per env |
| Cloud SQL `tier` | `db-custom-2-7680` | `db-custom-2-7680` | Identical sizing |
| Cloud SQL `availability_type` | default (ZONAL) | `REGIONAL` | prd has multi-zone HA, rec does not |
| Cloud SQL `point_in_time_recovery` | default (true) | explicit `true` | Same behaviour, explicit in prd |
| `deletion_protection` | `true` | `true` | Identical |
| Storage `force_destroy` | default `false` | default `false` | Identical |
| Cloud Run `LOG_LEVEL` | `DEBUG` | `INFO` | Verbose logs in rec, quiet in prd |
| `alerts_enabled` | `true` | `true` | Identical |
| WIF provider | `projects/899997885944/.../man-np-ado-pool/providers/man-np-ado-rw` | `projects/899997885944/.../man-p-ado-pool/providers/man-p-ado-rw` | Different pools, same admin project |

### The one real gap to decide

`rec` database is single-zone (`availability_type` defaults to `ZONAL`), whereas `prd` is `REGIONAL`. This is a cost vs. iso-prod trade-off:

- **Keep as is (single-zone rec):** cheaper, but rec cannot catch HA regressions
- **Align rec to REGIONAL:** truly iso-prod, costs roughly 2× the Cloud SQL bill in rec

This is a product decision, not a technical one. Flagged for discussion — no change made yet.

---

## 3. Are there any remaining blockers in the code?

### Blockers cleared

| # | Issue | Resolution |
|---|---|---|
| 1 | `<NP_PROJECT_NUMBER>` in `.azure-pipelines/variables/{dev,rec}.yml` | Filled with `899997885944` (admin confirmed same pool project as prod) |
| 2 | `REPLACE_WITH_SHARED_VPC_NAME` / `REPLACE_WITH_SHARED_SUBNET_NAME` in all three tfvars | Filled from admin console + admin screenshot |
| 3 | Bootstrap bucket names incoherent with environment backends | Aligned: `man-sri-np-tfstate`, `man-sri-p-tfstate` |
| 4 | Bootstrap missing prod project in `project_ids` | Added `man-prj-sri-p` |
| 5 | `variable "labels"` unused in environments | Wired to `module.labels.extra_labels` |
| 6 | Environment `outputs.tf` empty | Populated with Cloud Run URI, DB connection, registry URL, bucket names, VPC connector |
| 7 | Google provider version `>= 5.0.0` (unbounded) in modules | Pinned to `~> 5.0` |
| 8 | Cloud SQL did not enforce SSL | Added `ssl_mode = "ENCRYPTED_ONLY"` in [modules/database/main.tf:32](infra-sri/modules/database/main.tf#L32) |
| 9 | `variable "labels"` declared but unused in networking module | Removed |

Every environment passes `terraform validate`:

```
environments/dev — Success! The configuration is valid.
environments/rec — Success! The configuration is valid.
environments/prd — Success! The configuration is valid.
bootstrap         — Success! The configuration is valid.
```

And `terraform fmt -recursive -check` reports zero changes.

### Non-code blockers still owned by the admin

These cannot be fixed by editing code — they require admin action on GCP IAM or resources:

| # | Action | Owner |
|---|---|---|
| A | Confirm or grant `roles/compute.networkUser` on subnet `man-spoke-snet-lz-np-sri-01` to `sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com` | Manitou platform admin |
| B | Confirm or grant `roles/compute.networkUser` on subnet `man-spoke-snet-lz-prod-sri-01` to `sa-man-p-ado-devops@man-prj-sri-p.iam.gserviceaccount.com` | Manitou platform admin |
| C | Create `man-sri-p-tfstate` bucket, OR grant `a.amoussou.ext` `roles/storage.admin` on `man-prj-sri-p` temporarily | Manitou platform admin |

**Without A or B, the Serverless VPC Access connector creation fails at apply time.** Without C, prod cannot bootstrap.

### Verdict

**Code: ready at 100 %.** All placeholders filled, all validators green, SSL and hardening in place.

**End-to-end deployment: ready once the three admin-side items above are confirmed.** The code does not wait on any further information from me or the admin.

---

## 4. Are all Manitou CDC requirements honoured?

Cross-checked against [CLAUDE.md](infra-sri/CLAUDE.md) (mirror of the CDC).

### Compliance matrix

| CDC rule | Evidence | Status |
|---|---|---|
| Terraform HCL exclusively | No Pulumi/CDK/CloudFormation file in repo | ✅ |
| GCP exclusively | No `aws_*` or `azurerm_*` resource | ✅ |
| Vertex AI / Gemini | `VERTEX_AI_MODEL = "gemini-2.0-flash"` in [environments/dev/main.tf:176](infra-sri/environments/dev/main.tf#L176) | ✅ |
| No external LLM API | No `openai`, `anthropic`, `mistral` in env vars | ✅ |
| GCS state backend, versioning, encryption, restricted access | [bootstrap/main.tf:29-40](infra-sri/bootstrap/main.tf#L29-L40) | ✅ |
| Cloud SQL private IP only | `ipv4_enabled = false` in [modules/database/main.tf:30](infra-sri/modules/database/main.tf#L30) | ✅ |
| Cloud SQL SSL required | `ssl_mode = "ENCRYPTED_ONLY"` in [modules/database/main.tf:32](infra-sri/modules/database/main.tf#L32) | ✅ (added) |
| Deletion protection on stateful resources | `deletion_protection = true` on rec/prd Cloud SQL | ✅ |
| `for_each` only, no `count` | No occurrence of `count =` in modules or envs | ✅ |
| Additive IAM (`google_project_iam_member`) | No `google_project_iam_binding` in repo | ✅ |
| No Owner/Editor at SA level | SAs are admin-provisioned; module `iam` only reads them as data sources | ✅ |
| No wildcard IAM (`allUsers`, `allAuthenticatedUsers`) | Zero occurrence | ✅ |
| No hardcoded secrets | `random_password` generates DB password; API keys injected via Secret Manager versions | ✅ |
| Labels on every resource that supports them | `module.labels.standard` / `user_labels` wired on compute, database, storage, registry, secrets, monitoring | ✅ |
| Every module has `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` | Verified across all 12 modules | ✅ |
| Provider constraints pinned | `terraform ~> 1.5`, `google ~> 5.0` (modules), `~> 5.40` (envs), `random ~> 3.5` | ✅ |
| Naming convention `{org}-{project}-{env}-{service}-{resource}` | `local.naming_prefix = "${org}-${project}-${env}"` used on every resource | ✅ |
| English-only artefacts | Zero French string in `.tf`, `.yml`, or `.md` under non-draft paths | ✅ |
| Author attribution to Armand Amoussou | All file headers carry `# Author: Armand Amoussou` | ✅ |

### Dead / questionable code removed in this pass

- `variable "labels"` in [modules/networking/variables.tf](infra-sri/modules/networking/variables.tf) was declared but never consumed — removed
- `labels = module.labels.standard` passed to the networking module in all three envs was a no-op — removed

### Items to clarify with product / platform owners

These are not violations, but open questions worth raising:

1. **Double pipeline.** The repo contains both `.gitlab-ci.yml` (plus `.gitlab/ci/`) and `.azure-pipelines/` with WIF via the admin template. The Git remote is GitLab. Manitou admin's template is Azure DevOps. One of two situations likely applies:
   - **GitLab is source-of-truth AND source of CI** → `.azure-pipelines/` is dead code and should be deleted.
   - **GitLab hosts source only; Azure DevOps runs the real deployment** → `.gitlab-ci.yml` should be reduced to a minimal validate-and-lint pipeline, not a deployer.

   No code change until this is confirmed with Manitou.

2. **rec availability_type.** See section 2 — flagged as a product decision.

---

## Operational next steps

1. **Confirm admin items A, B, C** (section 3)
2. **Clarify CI/CD duality** (section 4, item 1)
3. **Decide on rec HA** (section 2, end)
4. Run `bootstrap/` for non-prod (I have `editor` on `man-prj-sri-np`)
5. Merge `fix/develop` → `develop` to trigger the first `dev` pipeline run

---

**End of dossier.**
