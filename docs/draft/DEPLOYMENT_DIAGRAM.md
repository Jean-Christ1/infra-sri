# infra-sri — Deployment Diagram & SA Permissions

**Author:** Armand Amoussou
**Last updated:** 2026-04-15
**Purpose:** Clear schema of the Terraform-deployed infrastructure and current SA permission matrix. Shared with the Manitou platform admin.

---

## Deployment schema — what Terraform deploys

```
╔══════════════════════════════════════════════════════════════════════════════════╗
║  SERVICE PROJECT — Terraform owner                                               ║
║  NP : man-prj-sri-np         (809012645886)                                      ║
║   P : man-prj-sri-p          (173243318996)                                      ║
║                                                                                  ║
║  ┌────────────────────────────────────────────────────────────────────────────┐  ║
║  │ APIs activées (google_project_service)                                     │  ║
║  │  run, sqladmin, secretmanager, artifactregistry, cloudscheduler,           │  ║
║  │  vpcaccess, aiplatform, logging, monitoring, storage                       │  ║
║  └────────────────────────────────────────────────────────────────────────────┘  ║
║                                                                                  ║
║  ┌────────────────────────────────────────────────────────────────────────────┐  ║
║  │ INGRESS TRAFFIC                                                            │  ║
║  │   Cloud Scheduler (daily batch, OIDC) ──POST──▶  Cloud Run API             │  ║
║  └─────────────────────────────────────────────────────┬──────────────────────┘  ║
║                                                        │                         ║
║  ┌─────────────────────────────────────────────────────▼──────────────────────┐  ║
║  │ COMPUTE                                                                    │  ║
║  │   google_cloud_run_v2_service  "man-sri-{env}-run-api"                     │  ║
║  │     runtime SA : sa-man-{np,p}-run-ops                                     │  ║
║  │     sizing     : 1CPU/512Mi (dev)   2CPU/2Gi (rec, prd)                    │  ║
║  │     env vars   : GCP_PROJECT_ID, VERTEX_AI_MODEL=gemini-2.0-flash,         │  ║
║  │                 DB_PORT=5432, DB_NAME, LOG_LEVEL, LLM_PROVIDER=vertex_ai   │  ║
║  │     secret env : DB_HOST, DB_USER, DB_PASSWORD, APP_SECRET_KEY,            │  ║
║  │                 NEWS_API_KEY  (via secret_key_ref)                         │  ║
║  │     egress     : via VPC Access Connector ↓                                │  ║
║  └────────────────────────┬───────────────────────────────────────────────────┘  ║
║                           │                                                      ║
║  ┌────────────────────────▼───────────────────────────────────────────────────┐  ║
║  │ VPC ACCESS CONNECTOR   (service managé, PAS un VPC)                        │  ║
║  │   google_vpc_access_connector  "man-sri-{env}-vpc-conn"                    │  ║
║  │     /28 dédié SRI : dev 10.8.0.0/28, rec 10.8.1.0/28, prd 10.9.0.0/28      │  ║
║  │     network = <data.google_compute_network.shared_vpc.name>  (lecture)     │  ║
║  └────────────────────────┬───────────────────────────────────────────────────┘  ║
║                           │ private IP egress                                    ║
║  ┌────────────────────────▼───────────────────────────────────────────────────┐  ║
║  │ DATABASE                                                                   │  ║
║  │   google_sql_database_instance  PostgreSQL 15, db-f1-micro|db-custom-2-7680│  ║
║  │     ipv4_enabled = false         (private IP ONLY)                         │  ║
║  │     ssl_mode     = ENCRYPTED_ONLY                                          │  ║
║  │     HA           = REGIONAL (prd), ZONAL (dev/rec)                         │  ║
║  │     PITR + backups + deletion_protection (rec/prd)                         │  ║
║  │   google_sql_database + google_sql_user (password = random_password)       │  ║
║  └────────────────────────────────────────────────────────────────────────────┘  ║
║                                                                                  ║
║  ┌────────────────────────────────────────────────────────────────────────────┐  ║
║  │ SECRETS                                                                    │  ║
║  │   google_secret_manager_secret   × 6                                       │  ║
║  │     db-host, db-user, db-password, db-name   (remplis par Terraform)       │  ║
║  │     app-secret-key, news-api-key             (remplis out-of-band)         │  ║
║  │   IAM : secretAccessor → runtime SA (resource-level)                       │  ║
║  └────────────────────────────────────────────────────────────────────────────┘  ║
║                                                                                  ║
║  ┌──────────────────────────┐  ┌──────────────────────────────────────────────┐  ║
║  │ ARTIFACT REGISTRY        │  │ STORAGE  — 3 buckets GCS                     │  ║
║  │  google_artifact_..._repo│  │  data-raw        (STANDARD)                  │  ║
║  │  Docker, europe-west1    │  │  artifacts       (STANDARD)                  │  ║
║  │  cleanup policy          │  │  logs-archive    (NEARLINE, 365j)            │  ║
║  │  IAM: writer → CI/CD SA  │  │  UBLA + public-access prevention             │  ║
║  └──────────────────────────┘  │  IAM: objectViewer → runtime SA              │  ║
║                                └──────────────────────────────────────────────┘  ║
║                                                                                  ║
║  ┌──────────────────────────┐  ┌──────────────────────────────────────────────┐  ║
║  │ LOGGING                  │  │ MONITORING                                   │  ║
║  │  google_logging_..._sink │  │  google_monitoring_notification_channel email│  ║
║  │  → bucket logs-archive   │  │  google_monitoring_alert_policy              │  ║
║  │                          │  │    Cloud Run error rate, Cloud SQL CPU       │  ║
║  └──────────────────────────┘  └──────────────────────────────────────────────┘  ║
╚══════════════════════════════════════════════════════════════════════════════════╝

                                   ▲
                                   │ data source (lecture seule)
                                   │
┌──────────────────────────────────┴─────────────────────────────────────────────┐
│ HOST PROJECT — admin-owned, JAMAIS modifié par Terraform                       │
│  NP : man-host-project-non--3e952e05    P : man-host-project-prod-0cdde83e     │
│                                                                                │
│  Shared VPC          NP: man-spoke-vpc-lz-nonprod-01                           │
│                       P: man-spoke-vpc-lz-prod-01                              │
│  Shared Subnet       NP: man-spoke-snet-lz-np-sri-01   (10.193.128.0/26)       │
│                       P: man-spoke-snet-lz-prod-sri-01 (10.193.12.128/26)      │
└────────────────────────────────────────────────────────────────────────────────┘
```

---

## Admin rules — 100 % compliance proof

Grep-based evidence across the whole repo:

| Resource network | Count of `resource "..."` |
|---|---|
| `google_compute_network` (VPC) | **0** |
| `google_compute_subnetwork` | **0** |
| `google_compute_shared_vpc_*` | **0** |
| `google_compute_firewall` | **0** |
| `google_compute_route` / `router` / `router_nat` | **0** |

The `google_vpc_access_connector` is a managed GCP service (Serverless VPC Access), provisioned inside the **service project**. It is not a VPC. It only allows Cloud Run to reach the shared subnet over private IP.

The only lines that touch the host project networking are `data` blocks — pure reads, no writes possible.

---

## SA permission tables

### Non-prod `man-prj-sri-np`

#### SA `sa-man-np-ado-devops` — CI/CD Azure DevOps

| # | Role | Why | Status |
|---|---|---|---|
| 1 | `roles/artifactregistry.admin` | Push Docker images | ✅ granted |
| 2 | `roles/run.admin` | Deploy Cloud Run | ✅ granted |
| 3 | `roles/cloudsql.admin` | Create Cloud SQL | ✅ granted |
| 4 | `roles/secretmanager.admin` | Create secrets + versions | ✅ granted |
| 5 | `roles/storage.admin` | Buckets + TF state | ✅ granted |
| 6 | `roles/cloudscheduler.admin` | Create scheduler | ✅ granted |
| 7 | `roles/logging.admin` | Create log sink | ✅ granted |
| 8 | `roles/serviceusage.serviceUsageAdmin` | Enable APIs | ✅ granted |
| 9 | `roles/iam.serviceAccountUser` | Impersonate runtime SA | ✅ granted |
| 10 | `roles/iam.serviceAccountAdmin` | Bind roles on SAs | ✅ granted |
| 11 | `roles/aiplatform.user` | Vertex AI tests from CI | ✅ granted |
| 12 | `roles/bigquery.dataViewer` + `jobUser` | BQ reads | ✅ granted |
| 13 | `roles/viewer` | Global project read | ✅ granted |

#### SA `sa-man-np-run-ops` — Runtime Cloud Run

| # | Role | Why | Status |
|---|---|---|---|
| 1 | `roles/cloudsql.client` | Connect to Cloud SQL from the app | ✅ granted |
| 2 | `roles/secretmanager.secretAccessor` | Read runtime secrets | ✅ granted |
| 3 | `roles/aiplatform.user` | Call Gemini via Vertex AI | ✅ granted |
| 4 | `roles/logging.logWriter` | Write application logs | ✅ granted |
| 5 | `roles/storage.objectViewer` | Read objects from data-raw bucket | ✅ granted |
| 6 | `roles/run.invoker` | Invocable by OIDC Scheduler | ✅ granted |
| 7 | `roles/bigquery.dataViewer` + `jobUser` | BQ reads if app needs them | ✅ granted |

### Prod `man-prj-sri-p`

#### SA `sa-man-p-ado-devops` — CI/CD Azure DevOps

| # | Role | Why | Status |
|---|---|---|---|
| 1-10 | Same set as non-prod CI/CD | Full prod deploy | ⚠️ to confirm with admin (prod IAM rework pending) |

#### SA `sa-man-p-run-ops` — Runtime Cloud Run

| # | Role | Why | Status |
|---|---|---|---|
| 1 | `roles/cloudsql.client` | Prod Cloud SQL connection | ✅ granted |
| 2 | `roles/aiplatform.user` | Gemini via Vertex AI | ✅ granted |
| 3 | `roles/logging.logWriter` | Application logs | ✅ granted |
| 4 | `roles/secretmanager.secretAccessor` | Runtime secret reads | ✅ granted |
| 5 | `roles/run.invoker` | Invoked by Scheduler | ✅ granted |
| 6 | `roles/storage.objectAdmin` | Access to prod buckets | ✅ granted |

---

## Verdict

- Zero network resource creation on the host project — **admin rule respected at 100 %**
- Non-prod : CI/CD + Runtime permissions **complete** to run `terraform apply`
- Prod : runtime already correctly scoped, CI/CD to be reworked by the admin the same way as non-prod
