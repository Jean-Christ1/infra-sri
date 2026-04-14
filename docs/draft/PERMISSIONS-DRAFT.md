# Permissions Draft — infra-sri & SRI Application

**Author:** Armand Amoussou
**Purpose:** Draft inventory of GCP IAM permissions required (a) to deploy the `infra-sri` Terraform codebase and (b) to run the `supplier-risk-intelligence` application on the resulting infrastructure.

> Status: **DRAFT / WORKING DOCUMENT** — to be reviewed before sending to GCP admin.

---

## PART 1 — Missing Permissions to Deploy `infra-sri`

Context: deployment uses the identity `a.amoussou.ext@manitou-group.com`, member of the group `gcp.supply.supplier-risk.admins@manitou-group.com`. The group already has 17 roles (editor, cloudsql.admin, secretmanager.admin, storage.admin, artifactregistry.admin, run.admin, etc.).

The roles below are **the only ones missing** to allow a full `terraform apply` end-to-end on `man-prj-sri-np` (non-prod) and `man-prj-sri-p` (prod).

### 1.1 Missing Roles — Blocking Deployment

| # | Missing Role | Scope | Why It Is Needed | Terraform Resources That Fail Without It |
|---|---|---|---|---|
| 1 | `roles/resourcemanager.projectIamAdmin` | Project | Grants `resourcemanager.projects.setIamPolicy` — required to bind ANY role to a service account at project level. The `roles/editor` role intentionally excludes this permission. | `google_project_iam_member.project_roles` (Cloud SQL client, Vertex AI user, Log Writer bindings on each SA) |
| 2 | `roles/iam.serviceAccountAdmin` | Project | Grants `iam.serviceAccounts.create`, `.delete`, `.update`, `.setIamPolicy` — required to create service accounts AND to bind `roles/iam.serviceAccountUser` (impersonation) between the deploy SA and the app SA. | `google_service_account.service_accounts` (3 SAs), `google_service_account_iam_member.deploy_acts_as_app` |
| 3 | `roles/logging.configWriter` | Project | Grants `logging.sinks.create`, `.delete`, `.update`, `.get`, `.list` — required to create the log sink that routes application logs to the logs-archive bucket. | `google_logging_project_sink.archive_sink` |

### 1.2 Summary — What to Request from GCP Admin

> **"Please grant the following 3 predefined roles to the group `gcp.supply.supplier-risk.admins@manitou-group.com` on projects `man-prj-sri-np` and `man-prj-sri-p`:**
>
> 1. `roles/resourcemanager.projectIamAdmin`
> 2. `roles/iam.serviceAccountAdmin`
> 3. `roles/logging.configWriter`
>
> **All other roles required by the Terraform codebase are already granted to this group."**

### 1.3 What Is Already Granted (Reference — No Action Needed)

| Role | Purpose |
|---|---|
| `roles/editor` | Broad create/update on most resources |
| `roles/cloudsql.admin` | Cloud SQL instance provisioning |
| `roles/secretmanager.admin` | Secret Manager secrets and IAM |
| `roles/storage.admin` | GCS buckets and IAM |
| `roles/artifactregistry.admin` | Artifact Registry repos and IAM |
| `roles/run.admin` | Cloud Run services and IAM |
| `roles/compute.networkAdmin` | VPC, subnets, VPC access connector |
| `roles/compute.securityAdmin` | Firewall rules |
| `roles/cloudscheduler.admin` | Cloud Scheduler jobs |
| `roles/serviceusage.serviceUsageAdmin` | Enable/disable APIs |
| `roles/monitoring.admin` | Alert policies (optional) |
| `roles/vpcaccess.admin` | Serverless VPC Access connectors |

---

## PART 2 — Complete Permissions for SRI Application Runtime

This is the **exhaustive list of all GCP IAM permissions** the `supplier-risk-intelligence` application needs at runtime when deployed on `infra-sri`. This list is **complete — not limited to what is missing**, so the admin can validate the full runtime posture.

**Runtime identity:** Cloud Run service account `sri-{env}-sa-app` (created by the `iam` module).

### 2.1 Runtime Roles — All Services Used by the App

| # | GCP Service | Required Role | Reason |
|---|---|---|---|
| 1 | **Cloud SQL (Postgres 15)** | `roles/cloudsql.client` | Connect to Postgres via Cloud SQL Connector / Unix socket. Used by `asyncpg` via `postgresql+asyncpg://...`. |
| 2 | **Vertex AI (Gemini)** | `roles/aiplatform.user` | Invoke Gemini models (`gemini-2.0-flash`) via `vertexai.init()` + `GenerativeModel`. |
| 3 | **Secret Manager** | `roles/secretmanager.secretAccessor` | Read secrets (DB credentials, API keys, SMTP creds). Granted **per-secret** (resource-level) not project-level. |
| 4 | **Cloud Storage** | `roles/storage.objectAdmin` | Upload/download/list/delete objects in the 3 GCS buckets (raw, artifacts, logs-archive). Granted per-bucket. |
| 5 | **BigQuery** | `roles/bigquery.dataEditor` + `roles/bigquery.user` | Export BI views to BigQuery (optional warehouse provider). See section 2.3 below for exhaustive BQ detail. |
| 6 | **Cloud Logging** | `roles/logging.logWriter` | Write structured logs to Cloud Logging from Cloud Run container. |
| 7 | **Cloud Run (self)** | `roles/run.invoker` | Allow Cloud Scheduler SA to invoke the Cloud Run service (granted on the service, not the SA). |

### 2.2 Per-Service Permission Detail

#### Cloud SQL (REQUIRED)
| Permission | Purpose |
|---|---|
| `cloudsql.instances.connect` | Open a connection to the instance |
| `cloudsql.instances.get` | Read instance metadata (for Cloud SQL Connector) |

**Role:** `roles/cloudsql.client` (project-level)

#### Vertex AI / Gemini (REQUIRED — LLM Provider)
| Permission | Purpose |
|---|---|
| `aiplatform.endpoints.predict` | Call Gemini model inference |
| `aiplatform.models.get` | Resolve model metadata |
| `aiplatform.models.list` | List available models (optional) |

**Role:** `roles/aiplatform.user` (project-level)

#### Secret Manager (REQUIRED — 6 secrets)
| Permission | Purpose |
|---|---|
| `secretmanager.versions.access` | Read secret values at runtime |
| `secretmanager.secrets.get` | Read secret metadata |

**Role:** `roles/secretmanager.secretAccessor` — granted **per secret** (resource-level), not project-level.

Secrets accessed: `sri-{env}-secret-db-password`, `sri-{env}-secret-gemini-api-key`, `sri-{env}-secret-newsapi`, `sri-{env}-secret-smtp-password`, etc.

#### Cloud Storage (REQUIRED — 3 buckets)
| Permission | Purpose |
|---|---|
| `storage.objects.create` | Upload report/artifact files |
| `storage.objects.get` | Download objects |
| `storage.objects.list` | List bucket contents |
| `storage.objects.delete` | Remove obsolete artifacts |
| `storage.objects.update` | Update object metadata |
| `storage.buckets.get` | Read bucket metadata |

**Role:** `roles/storage.objectAdmin` — granted **per bucket** (resource-level).

Buckets: `sri-{env}-bucket-raw`, `sri-{env}-bucket-artifacts`, `sri-{env}-bucket-logs-archive`.

#### BigQuery (REQUIRED — Complete List) ★

The application exports 6 BI views from PostgreSQL to BigQuery when `WAREHOUSE_ENABLED=true` + `WAREHOUSE_PROVIDER=bigquery`. **This is an exhaustive list — do not omit any.**

| Permission | Purpose | Used By |
|---|---|---|
| `bigquery.datasets.create` | Create dataset `supplier_risk_intelligence` (idempotent) | `client.create_dataset(ds, exists_ok=True)` |
| `bigquery.datasets.get` | Read dataset metadata | Health check and table ops |
| `bigquery.datasets.list` | List datasets for connectivity health check | `client.list_datasets(max_results=1)` |
| `bigquery.datasets.update` | Modify dataset properties (location, labels) | Initial setup |
| `bigquery.tables.create` | Create BI view target tables | `client.load_table_from_json(...)` with new table |
| `bigquery.tables.delete` | Drop table on `WRITE_TRUNCATE` (implicit) | Replace-table export pattern |
| `bigquery.tables.get` | Read table schema/metadata | Verify target before load |
| `bigquery.tables.list` | Enumerate tables in dataset | Reconciliation |
| `bigquery.tables.update` | Update schema on reload | Schema evolution |
| `bigquery.tables.getData` | Read table rows | Not used by writer but part of role |
| `bigquery.tables.updateData` | Insert/append/truncate rows | `load_table_from_json(...)` |
| `bigquery.jobs.create` | Submit load jobs (JSON → BigQuery) | Every export run |
| `bigquery.jobs.get` | Poll job status until completion | Load job monitoring |
| `bigquery.jobs.list` | List recent jobs | Optional diagnostics |

**Roles (combined):**
- `roles/bigquery.dataEditor` — covers all table/dataset create/update/data permissions
- `roles/bigquery.user` — covers `jobs.create`, `jobs.get`, `jobs.list`

**Scope:** project-level is simplest. Can be narrowed to dataset-level on `supplier_risk_intelligence` if required.

**Tables exported:** `v_latest_scores`, `v_supplier_signals`, `v_risk_alerts`, `v_scoring_history`, `v_dimension_scores`, `v_audit_trail`.

**Dataset config:**
- `WAREHOUSE_BQ_PROJECT` — GCP project ID
- `WAREHOUSE_BQ_DATASET` — default `supplier_risk_intelligence`
- `WAREHOUSE_BQ_LOCATION` — default `EU`

#### Cloud Logging (REQUIRED)
| Permission | Purpose |
|---|---|
| `logging.logEntries.create` | Write structured log entries |

**Role:** `roles/logging.logWriter` (project-level). Required for Cloud Run stdout forwarding.

#### Cloud Run Invoker (For Cloud Scheduler SA, not App SA)
| Permission | Purpose |
|---|---|
| `run.routes.invoke` | Allow Cloud Scheduler to POST to the Cloud Run URL |

**Role:** `roles/run.invoker` — granted to the **Scheduler SA** on the Cloud Run service (resource-level).

### 2.3 NOT Used at Runtime (Confirmed by Code Audit)

| Service | Reason Not Used |
|---|---|
| Pub/Sub | No message queuing — HTTP trigger via Cloud Scheduler |
| Cloud Tasks | External scheduler pattern (no task queues) |
| Cloud Trace | Not explicitly instrumented |
| Cloud Monitoring (custom metrics) | No `create_time_series` calls |
| Cloud KMS | Default GMEK encryption used |
| Artifact Registry (runtime) | Only used by CI/CD to push images, not by app at runtime |
| `roles/servicemanagement.serviceConsumer` | Only needed if Google ADK with `GOOGLE_ADK_SESSION_SERVICE=vertex_ai` is enabled (currently not) |

### 2.4 Summary Table — App Runtime SA Final Bindings

This is what the Terraform `iam` module must bind to `sri-{env}-sa-app`:

| Role | Scope (Project / Resource-level) |
|---|---|
| `roles/cloudsql.client` | Project |
| `roles/aiplatform.user` | Project |
| `roles/logging.logWriter` | Project |
| `roles/secretmanager.secretAccessor` | Per-secret (6 secrets) |
| `roles/storage.objectAdmin` | Per-bucket (3 buckets) |
| `roles/bigquery.dataEditor` | Project (or dataset-level) |
| `roles/bigquery.user` | Project (or dataset-level) |

**Total distinct roles: 7**
**Total bindings to create:** 3 (project-level) + 6 (secret-level) + 3 (bucket-level) + 2 (BQ, project-level) = **14 bindings**.

### 2.5 Other Service Accounts (Reminder — Already in Terraform)

| SA | Role | Scope | Purpose |
|---|---|---|---|
| `sri-{env}-sa-deploy` | `roles/artifactregistry.writer` | Repo-level | Push Docker images from CI |
| `sri-{env}-sa-deploy` | `roles/run.admin` | Service-level | Deploy Cloud Run revisions |
| `sri-{env}-sa-deploy` | `roles/iam.serviceAccountUser` | On `sa-app` | Impersonate app SA during deploy |
| `sri-{env}-sa-scheduler` | `roles/run.invoker` | Service-level | Trigger daily batch run |

---

## Notes

1. **BigQuery is declared OPTIONAL in code** (disabled by default: `WAREHOUSE_ENABLED=false`), but since the user explicitly requires complete BigQuery permissions in this draft, sections 2.2 (BigQuery) and 2.4 assume it **will be enabled** in production.
2. All roles above are **predefined roles** — no custom role required.
3. Resource-level IAM (per-bucket, per-secret, per-service) follows the least-privilege refactor applied in the Terraform modules (`modules/storage`, `modules/secrets`, `modules/compute`, `modules/registry`).
4. This document is a **draft**; final version should be reviewed against `CDC_Deploiement_Infra_GCP_SRI_Manitou.docx` before sending to the GCP admin.
