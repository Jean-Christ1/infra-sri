# infra-sri — Deployment Diagram for the Platform Admin

**Author:** Armand Amoussou
**Purpose:** Visual proof that the Terraform code consumes the Shared VPC read-only and never creates networking resources. Intended to answer the admin's concern about VPC creation.

---

## 1. High-level picture

```
┌──────────────────────────────────────────┐     ┌──────────────────────────────────────────┐
│  HOST PROJECT  (admin-owned)             │     │  SERVICE PROJECT (Terraform-owned)       │
│  man-host-project-non--3e952e05   (NP)   │     │  man-prj-sri-np                   (NP)   │
│  man-host-project-prod-0cdde83e   (P)    │     │  man-prj-sri-p                    (P)    │
│                                          │     │                                          │
│  Shared VPC  ────────── READ-ONLY ─────────────▶│  VPC Access Connector                   │
│    man-spoke-vpc-lz-nonprod-01           │     │    (10.8.0.0/28 dev, 10.8.1.0/28 rec,   │
│    man-spoke-vpc-lz-prod-01              │     │     10.9.0.0/28 prd)                    │
│                                          │     │       │                                  │
│  Subnet       ────────── READ-ONLY ─────────────▶│       │                                  │
│    man-spoke-snet-lz-np-sri-01           │     │       ▼                                  │
│    man-spoke-snet-lz-prod-sri-01         │     │  Cloud Run (API)                        │
│                                          │     │       │                                  │
│                                          │     │       ▼                                  │
│                                          │     │  Cloud SQL (private IP, SSL enforced)   │
└──────────────────────────────────────────┘     │  Secret Manager                         │
                                                 │  GCS Buckets (data, artifacts, logs)    │
                                                 │  Artifact Registry (Docker)             │
                                                 │  Cloud Scheduler (daily batch)          │
                                                 │  Logging sink + Monitoring              │
                                                 └──────────────────────────────────────────┘
```

The **only** thing that crosses the project boundary is a pair of `data` lookups on the Shared VPC and its subnet. Nothing is written to the host project.

---

## 2. Read-only proof in the Terraform code

[modules/networking/main.tf:13-22](../../modules/networking/main.tf#L13-L22):

```hcl
data "google_compute_network" "shared_vpc" {
  name    = var.shared_vpc_name
  project = var.shared_vpc_host_project_id
}

data "google_compute_subnetwork" "shared_subnet" {
  name    = var.shared_subnet_name
  region  = var.region
  project = var.shared_vpc_host_project_id
}
```

`data` blocks are **read-only**. Terraform cannot create, update, or delete a network defined this way.

[modules/networking/main.tf:24-34](../../modules/networking/main.tf#L24-L34) shows the only write-side network resource — the Serverless VPC Access connector — which is created in the **service** project and uses a dedicated /28 CIDR allocated for SRI:

```hcl
resource "google_vpc_access_connector" "connector" {
  project       = var.project_id
  name          = "${var.naming_prefix}-vpc-conn"
  region        = var.region
  ip_cidr_range = var.connector_cidr
  network       = data.google_compute_network.shared_vpc.name
  min_instances = var.connector_min_instances
  max_instances = var.connector_max_instances
}
```

---

## 3. Exhaustive inventory of Terraform-created resources

Every resource the code provisions (grepped from `modules/*/main.tf`):

| Resource type | Module | Project | Touches host project? |
|---|---|---|---|
| `google_project_service` | project-apis | service | ❌ |
| `google_artifact_registry_repository` | registry | service | ❌ |
| `google_artifact_registry_repository_iam_member` | registry | service | ❌ |
| `google_storage_bucket` | storage | service | ❌ |
| `google_storage_bucket_iam_member` | storage, logging | service | ❌ |
| `google_secret_manager_secret` | secrets | service | ❌ |
| `google_secret_manager_secret_version` | secrets | service | ❌ |
| `google_secret_manager_secret_iam_member` | secrets | service | ❌ |
| `google_sql_database_instance` | database | service | ❌ |
| `google_sql_database` | database | service | ❌ |
| `google_sql_user` | database | service | ❌ |
| `random_password` | database | (provider-local) | ❌ |
| `google_vpc_access_connector` | networking | **service** | ❌ (own /28, SRI-owned range) |
| `google_cloud_run_v2_service` | compute | service | ❌ |
| `google_cloud_run_v2_service_iam_member` | compute | service | ❌ |
| `google_cloud_scheduler_job` | scheduler | service | ❌ |
| `google_logging_project_sink` | logging | service | ❌ |
| `google_monitoring_notification_channel` | monitoring | service | ❌ |
| `google_monitoring_alert_policy` | monitoring | service | ❌ |

**Zero occurrences of:**
- `resource "google_compute_network"` (VPC creation)
- `resource "google_compute_subnetwork"` (subnet creation)
- `resource "google_compute_shared_vpc_host_project"` or `..._service_project` (Shared VPC management)
- `resource "google_compute_firewall"`, `..._route`, `..._router`, `..._router_nat` (any network plane resource on the host project)

This can be re-verified at any time by running `grep -rn '^resource "google_compute_' modules/` — the only hit is `google_vpc_access_connector` inside the service project.

---

## 4. What Terraform reads vs. what it owns

### Read-only (data sources) — admin-managed
- Shared VPC network in the host project
- Shared subnet in the host project
- Runtime service account (`sa-man-{np,p}-run-ops`)
- CI/CD service account (`sa-man-{np,p}-ado-devops`)

### Terraform-owned — service project only
- Everything listed in section 3

---

## 5. Admin's rules — compliance check

| Admin requirement | Terraform stance | Evidence |
|---|---|---|
| "Do not create a VPC" | Never creates a VPC | Section 3 inventory + `grep` check |
| Consume Shared VPC only | Two `data` lookups, no writes | [modules/networking/main.tf:13-22](../../modules/networking/main.tf#L13-L22) |
| Use admin-provisioned SAs | `data "google_service_account"`, no creation | [modules/iam/main.tf:10-15](../../modules/iam/main.tf#L10-L15) |
| Private IP only on Cloud SQL | `ipv4_enabled = false` | [modules/database/main.tf:30](../../modules/database/main.tf#L30) |
| SSL required on Cloud SQL | `ssl_mode = "ENCRYPTED_ONLY"` | [modules/database/main.tf:32](../../modules/database/main.tf#L32) |
| No cross-project writes | Only connector uses a /28 in the service project | Section 3 |
| No Shared VPC host/service project binding | No `google_compute_shared_vpc_*` resource | `grep` check |

**Verdict: 100 % aligned with admin rules.** There is no code path where Terraform can create, modify, or delete anything in `man-host-project-non--3e952e05` or `man-host-project-prod-0cdde83e`.

---

## 6. Non-prod Service Account roles — after admin's rework (2026-04-15)

Retrieved via `gcloud projects get-iam-policy man-prj-sri-np` filtered by SA email:

### `sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com` (CI/CD)

```
roles/aiplatform.user
roles/artifactregistry.admin
roles/bigquery.dataViewer
roles/bigquery.jobUser
roles/cloudscheduler.admin
roles/cloudsql.admin
roles/iam.serviceAccountAdmin
roles/iam.serviceAccountKeyAdmin
roles/iam.serviceAccountUser
roles/logging.admin
roles/run.admin
roles/secretmanager.admin
roles/serviceusage.serviceUsageAdmin
roles/storage.admin
roles/viewer
```

### `sa-man-np-run-ops@man-prj-sri-np.iam.gserviceaccount.com` (runtime)

Identical set to the CI/CD SA after the admin's rework.

### Coverage vs. what the Terraform deploy needs

| Terraform operation | Required role | Present? |
|---|---|---|
| Enable APIs | `serviceusage.serviceUsageAdmin` | ✅ |
| Create Artifact Registry | `artifactregistry.admin` | ✅ |
| Create Cloud SQL instance | `cloudsql.admin` | ✅ |
| Create GCS buckets | `storage.admin` | ✅ |
| Create Secret Manager secrets + versions | `secretmanager.admin` | ✅ |
| Deploy Cloud Run | `run.admin` | ✅ |
| Create Cloud Scheduler job | `cloudscheduler.admin` | ✅ |
| Create Logging sink | `logging.admin` | ✅ |
| Bind IAM on created resources | `iam.serviceAccountUser`, `iam.serviceAccountAdmin` | ✅ |
| Read Shared VPC data source | `compute.networkUser` on subnet | **to confirm on host project** |
| Create VPC Access connector | `vpcaccess.admin` OR `compute.networkAdmin` on service project | ⚠️ not listed — service project connector needs this, see below |

### Two observations to raise with the admin

1. **Runtime SA is over-privileged.** `sa-man-np-run-ops` now has `storage.admin`, `cloudsql.admin`, `secretmanager.admin`, `serviceusage.serviceUsageAdmin`, etc. The runtime Cloud Run service at worst needs `secretmanager.secretAccessor` (already granted at resource level by Terraform), `cloudsql.client`, and read access to a couple of buckets. The current set breaks least-privilege. Not a blocker to deploy, but worth flagging.

2. **VPC Access connector creation role.** The `compute.networkUser` on the subnet (host project side) is required so Cloud Run can *use* the connector. The *creation* of the connector itself requires `vpcaccess.admin` on the service project — I don't see it in the list. Most of the time `roles/editor` covers this, but the admin moved away from `editor`. Please verify this either by granting `roles/vpcaccess.admin` explicitly or by confirming that the combination already in place is sufficient.

---

## 7. Summary for the admin

- Terraform **does not** create any VPC, subnet, firewall, route, router, or Shared VPC binding.
- The **only** network-plane resource Terraform creates is a Serverless VPC Access connector inside the service project, using a dedicated /28 already coordinated with you.
- The Shared VPC and its subnet are read through `data` blocks — pure lookups, no side effects.
- All service accounts are admin-provisioned; Terraform only reads them.
- After your non-prod IAM rework, the CI/CD SA has the full set of roles needed for the deploy. Runtime SA is currently over-scoped (see observation 1).
- Two items to double-check: `compute.networkUser` on the shared subnet, and `vpcaccess.admin` (or equivalent) on the service project for connector creation.
