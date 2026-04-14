# Admin Request — Final Blockers Before First Deployment

**Project:** Supplier Risk Intelligence (SRI)
**Author:** Armand Amoussou (kouassiarmand.amoussou@gmail.com)
**Scope:** GCP infrastructure deployment via Azure DevOps + Workload Identity Federation

---

## Context

The `infra-sri` Terraform codebase is ready. All code paths have been validated with `terraform validate` on `dev`, `rec`, `prd`, and `bootstrap`. Only four pieces of information are still required from the platform admin team before the first `terraform apply` can run.

The following has already been confirmed on my side via `gcloud`:

| Item | Value | Source |
|---|---|---|
| Non-prod service project | `man-prj-sri-np` (projectNumber `809012645886`) | `gcloud projects describe` |
| Prod service project | `man-prj-sri-p` (projectNumber `173243318996`) | `gcloud projects describe` |
| Non-prod Shared VPC host | `man-host-project-non--3e952e05` | `gcloud compute shared-vpc get-host-project man-prj-sri-np` |
| Prod Shared VPC host | `man-host-project-prod-0cdde83e` | `gcloud compute shared-vpc get-host-project man-prj-sri-p` |
| Non-prod Shared VPC name | `man-spoke-vpc-lz-nonprod-01` | Google Cloud console screenshot |
| Non-prod Shared subnet | `man-spoke-snet-lz-np-sri-01` (`10.193.128.0/26`, `europe-west1`) | Google Cloud console screenshot |
| Prod WIF provider path | `projects/899997885944/locations/global/workloadIdentityPools/man-p-ado-pool/providers/man-p-ado-rw` | Provided earlier by admin |
| Prod Azure service connection name | `sa-man-p-sri-cicd` | Provided earlier by admin |

---

## Questions

### 1. Non-prod WIF provider path

For prod you shared `projects/899997885944/...` (the admin project hosting `man-p-ado-pool`). What is the equivalent path for non-prod, i.e. the full value for `gcpWifProvider` on the non-prod Azure service connection? Expected shape:

```
projects/<NP_ADMIN_PROJECT_NUMBER>/locations/global/workloadIdentityPools/man-np-ado-pool/providers/man-np-ado-rw
```

This is required to unblock `dev` and `rec` pipeline runs.

### 2. Prod Shared VPC + subnet names

For non-prod the Google Cloud console shows the subnet shared to `man-prj-sri-np` as `man-spoke-snet-lz-np-sri-01` on VPC `man-spoke-vpc-lz-nonprod-01`. Could you confirm the exact equivalent on the prod host project `man-host-project-prod-0cdde83e`? Expected values:

- `shared_vpc_name` (prod)
- `shared_subnet_name` (prod)

### 3. `roles/compute.networkUser` on the Shared subnets

Could you confirm — or grant if missing — that the following bindings exist on the host projects, scoped to the specific subnets:

- `sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com` → `roles/compute.networkUser` on subnet `man-spoke-snet-lz-np-sri-01` (host `man-host-project-non--3e952e05`)
- `sa-man-p-ado-devops@man-prj-sri-p.iam.gserviceaccount.com` → `roles/compute.networkUser` on the prod subnet (host `man-host-project-prod-0cdde83e`)

Without this binding, creation of the Serverless VPC Access connector fails at apply time.

### 4. State buckets creation

My user account has `editor` on `man-prj-sri-np`, which is enough to run the bootstrap that creates `man-sri-np-tfstate`. I have no permissions on `man-prj-sri-p`, so I cannot run the bootstrap for prod.

Two options — please pick one:

- **Option A** — Grant `a.amoussou.ext@manitou-group.com` a temporary `roles/storage.admin` on `man-prj-sri-p` so I can run `terraform apply` in the `bootstrap/` folder for both envs.
- **Option B** — Your team creates the bucket `man-sri-p-tfstate` in `man-prj-sri-p` (STANDARD class, `europe-west1`, versioning on, UBLA on, public-access prevention enforced) and grants `roles/storage.objectAdmin` on it to `sa-man-p-ado-devops@man-prj-sri-p.iam.gserviceaccount.com`.

---

## Summary — What Unblocks The First Deployment

| # | Blocker | Owner | ETA needed |
|---|---|---|---|
| 1 | Non-prod WIF provider path | Admin | Before first `dev` pipeline run |
| 2 | Prod Shared VPC + subnet names | Admin | Before first `prd` plan |
| 3 | `compute.networkUser` on NP + prod subnets | Admin | Before first `apply` |
| 4 | Prod state bucket creation or equivalent permission | Admin | Before first `prd` apply |

Once items 1–4 are confirmed, the `develop` branch can run the full `dev` pipeline end-to-end without further intervention.

Thanks,
Armand
