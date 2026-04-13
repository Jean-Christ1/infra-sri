# infra-sri — Infrastructure as Code for Supplier Risk Intelligence

**Author:** Armand Amoussou (GitLab: [Armand_isds2021](https://gitlab.com/Armand_isds2021))
**IaC Tool:** Terraform | **Cloud:** Google Cloud Platform | **CI/CD:** GitLab CI/CD

---

## Overview

Terraform codebase for provisioning all GCP resources required by the **Supplier Risk Intelligence (SRI)** application. SRI is a multi-agent AI platform that monitors and scores supplier risk using Vertex AI (Gemini), Cloud Run, Cloud SQL, and automated batch processing.

The infrastructure supports three isolated environments and follows enterprise IaC best practices: modular design, remote state, least-privilege security, and full reproducibility.

> Requirements specification: `CDC_Deploiement_Infra_GCP_SRI_Manitou.docx`

---

## GCP Projects

| Environment | Project ID        | Purpose                                    | Sizing              |
|-------------|-------------------|--------------------------------------------|---------------------|
| `dev`       | `man-prj-sri-np`  | Development and integration testing        | Minimal (f1-micro)  |
| `rec`       | `man-prj-sri-np`  | Functional validation (Sourcing, Suppliers) | Production-equivalent |
| `prd`       | `man-prj-sri-p`   | Daily production scoring (20 suppliers)    | Full target (HA)    |

---

## Module Catalog

| Module         | GCP Service(s)                          | Purpose                                  | Priority |
|----------------|-----------------------------------------|------------------------------------------|----------|
| `project-apis` | Service Usage API                      | Enable required GCP APIs                 | P0       |
| `networking`   | VPC, Subnets, VPC Access, Firewall     | Network foundation, private connectivity | P0       |
| `iam`          | Service Accounts, IAM                  | Identity and access management           | P0       |
| `labels`       | Local only (no GCP resource)           | Centralized label generation             | P0       |
| `secrets`      | Secret Manager                         | Centralized credential storage           | P0       |
| `database`     | Cloud SQL PostgreSQL 15                | Transactional data storage (private IP)  | P0       |
| `storage`      | Cloud Storage (GCS)                    | Object storage (raw, artifacts, logs)    | P0       |
| `registry`     | Artifact Registry                      | Docker container image registry          | P0       |
| `compute`      | Cloud Run v2                           | Serverless application hosting           | P0       |
| `scheduler`    | Cloud Scheduler                        | Daily batch trigger (OIDC auth)          | P1       |
| `logging`      | Cloud Logging                          | Log routing, filtering, archival         | P1       |
| `monitoring`   | Cloud Monitoring                       | Alert policies, notifications            | P2       |

### Provisioning Order

```
1. project-apis     (no dependencies)
2. networking        --> depends on: project-apis
3. iam               --> depends on: project-apis
4. secrets           --> depends on: iam
5. database          --> depends on: networking, iam
6. storage           --> depends on: project-apis
7. registry          --> depends on: project-apis
8. compute           --> depends on: all above
9. scheduler         --> depends on: compute
10. logging          --> depends on: storage
11. monitoring       --> depends on: compute
```

---

## Terraform Resources — Complete Inventory per Module

### Module `project-apis`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_project_service` | `apis` | 12 | `serviceusage.services.enable`, `.disable`, `.get`, `.list` | `roles/serviceusage.serviceUsageAdmin` |

### Module `networking`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_compute_network` | `vpc` | 1 | `compute.networks.create`, `.delete`, `.get`, `.update`, `.updatePolicy` | `roles/compute.networkAdmin` |
| `google_compute_subnetwork` | `subnet` | 1 | `compute.subnetworks.create`, `.delete`, `.get`, `.update` | `roles/compute.networkAdmin` |
| `google_vpc_access_connector` | `connector` | 1 | `vpcaccess.connectors.create`, `.delete`, `.get`, `.list` | `roles/vpcaccess.admin` |
| `google_compute_firewall` | `allow_internal` | 1 | `compute.firewalls.create`, `.delete`, `.get`, `.update` | `roles/compute.securityAdmin` |
| `google_compute_firewall` | `deny_all_ingress` | 1 | `compute.firewalls.create`, `.delete`, `.get`, `.update` | `roles/compute.securityAdmin` |

### Module `iam`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_service_account` | `service_accounts` | 3 | `iam.serviceAccounts.create`, `.delete`, `.get`, `.update` | `roles/iam.serviceAccountAdmin` |
| `google_project_iam_member` | `project_roles` | 3 | `resourcemanager.projects.getIamPolicy`, `.setIamPolicy` | `roles/resourcemanager.projectIamAdmin` |
| `google_service_account_iam_member` | `deploy_acts_as_app` | 1 | `iam.serviceAccounts.getIamPolicy`, `.setIamPolicy` | `roles/iam.serviceAccountAdmin` |

### Module `secrets`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_secret_manager_secret` | `secrets` | 6 | `secretmanager.secrets.create`, `.delete`, `.get`, `.update` | `roles/secretmanager.admin` |
| `google_secret_manager_secret_iam_member` | `accessors` | 6 | `secretmanager.secrets.getIamPolicy`, `.setIamPolicy` | `roles/secretmanager.admin` |

### Module `database`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_sql_database_instance` | `main` | 1 | `cloudsql.instances.create`, `.delete`, `.get`, `.update` | `roles/cloudsql.admin` |
| `google_sql_database` | `app` | 1 | `cloudsql.databases.create`, `.delete`, `.get`, `.update` | `roles/cloudsql.admin` |
| `google_sql_user` | `app` | 1 | `cloudsql.users.create`, `.delete`, `.list`, `.update` | `roles/cloudsql.admin` |

### Module `storage`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_storage_bucket` | `buckets` | 3 | `storage.buckets.create`, `.delete`, `.get`, `.update`, `.list` | `roles/storage.admin` |
| `google_storage_bucket_iam_member` | `viewers` | 3 | `storage.buckets.getIamPolicy`, `.setIamPolicy` | `roles/storage.admin` |

### Module `registry`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_artifact_registry_repository` | `docker` | 1 | `artifactregistry.repositories.create`, `.delete`, `.get`, `.update` | `roles/artifactregistry.admin` |
| `google_artifact_registry_repository_iam_member` | `writers` | 1 | `artifactregistry.repositories.getIamPolicy`, `.setIamPolicy` | `roles/artifactregistry.admin` |

### Module `compute`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_cloud_run_v2_service` | `api` | 1 | `run.services.create`, `.delete`, `.get`, `.update` | `roles/run.admin` |
| `google_cloud_run_v2_service_iam_member` | `invokers` | 1 | `run.services.getIamPolicy`, `.setIamPolicy` | `roles/run.admin` |
| `google_cloud_run_v2_service_iam_member` | `admins` | 1 | `run.services.getIamPolicy`, `.setIamPolicy` | `roles/run.admin` |

> Cloud Run uses a custom service account (`template.service_account`), which requires `iam.serviceAccounts.actAs` = `roles/iam.serviceAccountUser` on the target SA.

### Module `scheduler`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_cloud_scheduler_job` | `batch` | 1 | `cloudscheduler.jobs.create`, `.delete`, `.get`, `.update` | `roles/cloudscheduler.admin` |

> The job uses `oidc_token` with a service account, which requires `iam.serviceAccounts.actAs` = `roles/iam.serviceAccountUser` on the scheduler SA.

### Module `logging`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_logging_project_sink` | `app_logs` | 1 | `logging.sinks.create`, `.delete`, `.get`, `.update` | `roles/logging.configWriter` |
| `google_storage_bucket_iam_member` | `sink_writer` | 1 | `storage.buckets.getIamPolicy`, `.setIamPolicy` | `roles/storage.admin` |

### Module `monitoring`

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_monitoring_notification_channel` | `email` | 1 | `monitoring.notificationChannels.create`, `.delete`, `.get`, `.update` | `roles/monitoring.notificationChannelEditor` |
| `google_monitoring_alert_policy` | `cloud_run_error_rate` | 1 | `monitoring.alertPolicies.create`, `.delete`, `.get`, `.update` | `roles/monitoring.alertPolicyEditor` |
| `google_monitoring_alert_policy` | `cloud_sql_cpu` | 1 | `monitoring.alertPolicies.create`, `.delete`, `.get`, `.update` | `roles/monitoring.alertPolicyEditor` |

### Module `bootstrap` (local backend, one-time setup)

| Terraform Resource | Code Name | Qty | Permissions Required (CRUD) | Minimum Predefined Role |
|---|---|---|---|---|
| `google_storage_bucket` | `tfstate` | 3 | `storage.buckets.create`, `.delete`, `.get`, `.update` | `roles/storage.admin` |
| `google_project_service` | `iam_api` | 1 | `serviceusage.services.enable`, `.get` | `roles/serviceusage.serviceUsageAdmin` |

**Total: 29 resource types, 54 instances across all modules.**

---

## GCP APIs — Complete Inventory

| # | API Name | API Identifier | Enabled on `man-prj-sri-np`? | Required by (module) | Impact if Disabled |
|---|---|---|---|---|---|
| 1 | Compute Engine API | `compute.googleapis.com` | Yes | networking | VPC, subnets, firewalls, VPC connector all blocked |
| 2 | Cloud Run Admin API | `run.googleapis.com` | Yes | compute | Cloud Run API service cannot be deployed |
| 3 | Artifact Registry API | `artifactregistry.googleapis.com` | Yes | registry | Docker repository cannot be created |
| 4 | Cloud SQL Admin API | `sqladmin.googleapis.com` | Yes | database | PostgreSQL instance, database, user blocked |
| 5 | Secret Manager API | `secretmanager.googleapis.com` | Yes | secrets | 6 secrets not created, application cannot start |
| 6 | Cloud Logging API | `logging.googleapis.com` | Yes | logging | Log sink not created, no automatic log archival |
| 7 | Vertex AI API | `aiplatform.googleapis.com` | Yes | iam (role for app SA) | Application cannot call Gemini for supplier scoring |
| 8 | Identity and Access Management API | `iam.googleapis.com` | Yes | iam | Service accounts cannot be created |
| 9 | Serverless VPC Access API | `vpcaccess.googleapis.com` | Yes | networking | Cloud Run cannot communicate with Cloud SQL over private IP |
| 10 | Cloud Scheduler API | `cloudscheduler.googleapis.com` | Yes | scheduler | No automatic daily trigger for the scoring batch |
| 11 | Cloud Storage API | `storage.googleapis.com` | Yes | storage, bootstrap | Buckets (data, artifacts, logs, tfstate) not created |
| 12 | Cloud Monitoring API | `monitoring.googleapis.com` | Yes | monitoring | No alert policies, no notification channels |
| 13 | Service Usage API | `serviceusage.googleapis.com` | Yes | project-apis | Prerequisite: without it no other API can be enabled by Terraform |
| 14 | IAM Service Account Credentials API | `iamcredentials.googleapis.com` | Yes | (implicit) scheduler, compute | Cloud Scheduler cannot generate OIDC tokens to invoke Cloud Run |
| 15 | Cloud Resource Manager API | `cloudresourcemanager.googleapis.com` | Yes | (implicit) iam | `google_project_iam_member` cannot read/write project IAM policies |

**Result: 15/15 required APIs are enabled. No action required.**

---

## IAM Roles — Complete Inventory

| # | Role | Description | Required by (resource) | Covered by `roles/editor`? | Indispensable (must be granted explicitly)? |
|---|---|---|---|---|---|
| 1 | `roles/serviceusage.serviceUsageAdmin` | Enable and disable project APIs | `google_project_service` (13 APIs) | Yes (`serviceusage.services.enable` included) | No |
| 2 | `roles/compute.networkAdmin` | Manage VPC networks and subnets | `google_compute_network`, `google_compute_subnetwork` | Yes (`compute.networks.*`, `compute.subnetworks.*` included) | No |
| 3 | `roles/compute.securityAdmin` | Manage firewall rules | `google_compute_firewall` (x2) | Yes (`compute.firewalls.*` included) | No |
| 4 | `roles/vpcaccess.admin` | Manage VPC Access connectors | `google_vpc_access_connector` | Yes (`vpcaccess.connectors.*` included) | No |
| 5 | `roles/iam.serviceAccountAdmin` | Create SAs and manage their IAM policies | `google_service_account` (x3), `google_service_account_iam_member` (x1) | Partially: SA creation yes, but `iam.serviceAccounts.setIamPolicy` excluded | **Yes** |
| 6 | `roles/resourcemanager.projectIamAdmin` | Grant IAM roles at project level | `google_project_iam_member` (x3: cloudsql.client, aiplatform.user, logging.logWriter) | No: `resourcemanager.projects.setIamPolicy` excluded from editor | **Yes** |
| 7 | `roles/secretmanager.admin` | Manage secrets and their IAM policies | `google_secret_manager_secret` (x6), `google_secret_manager_secret_iam_member` (x6) | Partially: secret creation yes, but `secretmanager.secrets.setIamPolicy` excluded | **Yes** |
| 8 | `roles/cloudsql.admin` | Manage Cloud SQL instances, databases, users | `google_sql_database_instance`, `google_sql_database`, `google_sql_user` | Yes (`cloudsql.instances.*`, `cloudsql.databases.*`, `cloudsql.users.*` included) | No |
| 9 | `roles/storage.admin` | Manage buckets and their IAM policies | `google_storage_bucket` (x6), `google_storage_bucket_iam_member` (x4) | Partially: bucket creation yes, but `storage.buckets.setIamPolicy` excluded | **Yes** |
| 10 | `roles/artifactregistry.admin` | Manage repositories and their IAM policies | `google_artifact_registry_repository`, `google_artifact_registry_repository_iam_member` | Partially: repo creation yes, but `artifactregistry.repositories.setIamPolicy` excluded | **Yes** |
| 11 | `roles/run.admin` | Manage Cloud Run services and their IAM policies | `google_cloud_run_v2_service`, `google_cloud_run_v2_service_iam_member` (x2) | Partially: service creation yes, but `run.services.setIamPolicy` excluded | **Yes** |
| 12 | `roles/iam.serviceAccountUser` | Act as (impersonate) a service account | Implicit for `google_cloud_run_v2_service` (service_account) and `google_cloud_scheduler_job` (oidc_token) | No: `iam.serviceAccounts.actAs` excluded from editor | **Yes** |
| 13 | `roles/cloudscheduler.admin` | Manage Cloud Scheduler jobs | `google_cloud_scheduler_job` | Yes (`cloudscheduler.jobs.*` included) | No |
| 14 | `roles/logging.configWriter` | Manage log sinks and exclusions | `google_logging_project_sink` | No: `logging.sinks.create` excluded by org policy | **Yes** |
| 15 | `roles/monitoring.alertPolicyEditor` | Manage alert policies | `google_monitoring_alert_policy` (x2) | Yes (`monitoring.alertPolicies.*` included) | No |
| 16 | `roles/monitoring.notificationChannelEditor` | Manage notification channels | `google_monitoring_notification_channel` | Yes (`monitoring.notificationChannels.*` included) | No |

---

## IAM Roles Status for `a.amoussou.ext@manitou-group.com` on `man-prj-sri-np`

> The user `a.amoussou.ext@manitou-group.com` has **no direct roles** on the project.
> All available roles are inherited via group membership: `gcp.supply.supplier-risk.admins@manitou-group.com`.

| # | Role | Available? | Source | Missing? | Allows to Manage |
|---|---|---|---|---|---|
| 1 | `roles/editor` | Yes | Group | -- | General resource creation (VPC, SQL, Run, Storage, etc.) |
| 2 | `roles/iam.serviceAccountUser` | Yes | Group | -- | Impersonate service accounts (Cloud Run, Scheduler) |
| 3 | `roles/iam.serviceAccountKeyAdmin` | Yes | Group | -- | Create and manage SA keys |
| 4 | `roles/iam.serviceAccountTokenCreator` | Yes | Group | -- | Generate SA tokens (short-lived credentials) |
| 5 | `roles/run.admin` | Yes | Group | -- | Cloud Run services and their IAM policies |
| 6 | `roles/run.developer` | Yes | Group | -- | Deploy Cloud Run revisions |
| 7 | `roles/run.invoker` | Yes | Group | -- | Invoke Cloud Run services |
| 8 | `roles/cloudsql.admin` | Yes | Group | -- | Cloud SQL instances, databases, users |
| 9 | `roles/cloudsql.client` | Yes | Group | -- | Connect to Cloud SQL instances |
| 10 | `roles/secretmanager.admin` | Yes | Group | -- | Secrets and their IAM policies |
| 11 | `roles/secretmanager.secretAccessor` | Yes | Group | -- | Read secret values |
| 12 | `roles/storage.admin` | Yes | Group | -- | Buckets and their IAM policies |
| 13 | `roles/storage.objectAdmin` | Yes | Group | -- | Objects inside buckets |
| 14 | `roles/artifactregistry.admin` | Yes | Group | -- | Artifact Registry repositories and their IAM policies |
| 15 | `roles/cloudscheduler.admin` | Yes | Group | -- | Cloud Scheduler jobs |
| 16 | `roles/aiplatform.user` | Yes | Group | -- | Use Vertex AI resources (predictions, models) |
| 17 | `roles/logging.logWriter` | Yes | Group | -- | Write log entries |
| 18 | `roles/serviceusage.serviceUsageAdmin` | **No** | -- | **Missing** | Enable/disable GCP APIs via Terraform |
| 19 | `roles/compute.networkAdmin` | **No** | -- | **Missing** | VPC networks, subnets (covered by editor, see note) |
| 20 | `roles/compute.securityAdmin` | **No** | -- | **Missing** | Firewall rules (covered by editor, see note) |
| 21 | `roles/vpcaccess.admin` | **No** | -- | **Missing** | VPC Access connectors (covered by editor, see note) |
| 22 | `roles/iam.serviceAccountAdmin` | **No** | -- | **Missing** | Create SAs and manage their IAM policies |
| 23 | `roles/resourcemanager.projectIamAdmin` | **No** | -- | **Missing** | Grant IAM roles at project level |
| 24 | `roles/logging.configWriter` | **No** | -- | **Missing** | Log sinks and exclusions |
| 25 | `roles/monitoring.alertPolicyEditor` | **No** | -- | **Missing** | Alert policies (covered by editor, see note) |
| 26 | `roles/monitoring.notificationChannelEditor` | **No** | -- | **Missing** | Notification channels (covered by editor, see note) |

> **Note:** Roles marked "covered by editor" are not blocking because `roles/editor` (already granted via group) includes the necessary permissions. Only the roles below are **actually blocking deployment**:

### Roles to Request from Admin

| # | Role to Add | On Principal | Reason | Resources Unblocked |
|---|---|---|---|---|
| 1 | `roles/resourcemanager.projectIamAdmin` | `a.amoussou.ext@manitou-group.com` or group | `roles/editor` excludes `setIamPolicy` at project level | 3 project-level IAM bindings (cloudsql.client, aiplatform.user, logging.logWriter on SA app) |
| 2 | `roles/iam.serviceAccountAdmin` | `a.amoussou.ext@manitou-group.com` or group | `roles/editor` excludes `setIamPolicy` on service accounts | SA creation (x3) + deploy-impersonates-app binding |
| 3 | `roles/logging.configWriter` | `a.amoussou.ext@manitou-group.com` or group | `roles/editor` excludes `logging.sinks.create` under org policy | Log sink for automatic archival to GCS |

---

## Quick Start

```bash
# Clone
git clone https://gitlab.com/llm-ai-agents-agentic-ai/infra-sri.git
cd infra-sri

# Authenticate
gcloud auth login
gcloud auth application-default login
gcloud config set project man-prj-sri-np

# Deploy dev environment
cd environments/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars

# Teardown
terraform destroy -var-file=terraform.tfvars
```

> For the complete local deployment procedure, see [`docs/local-deployment-guide.md`](docs/local-deployment-guide.md).

---

## Directory Structure

```
infra-sri/
├── modules/                # Reusable Terraform modules (1 per GCP service)
│   ├── project-apis/       # GCP API activation
│   ├── networking/         # VPC, subnets, connectors, firewall
│   ├── iam/                # Service accounts and role bindings
│   ├── labels/             # Centralized label generation (Manitou convention)
│   ├── secrets/            # Secret Manager entries
│   ├── database/           # Cloud SQL PostgreSQL
│   ├── storage/            # GCS buckets
│   ├── registry/           # Artifact Registry
│   ├── compute/            # Cloud Run service
│   ├── scheduler/          # Cloud Scheduler job
│   ├── logging/            # Log sinks and archival
│   └── monitoring/         # Alert policies and notifications
├── environments/           # Per-environment configurations
│   ├── dev/                # Development (man-prj-sri-np)
│   ├── rec/                # Acceptance testing (man-prj-sri-np)
│   └── prd/                # Production (man-prj-sri-p)
├── bootstrap/              # One-time setup: GCS state buckets (local backend)
├── docs/                   # Architecture and operational documentation
├── scripts/                # Helper scripts (validate, plan, apply, destroy)
└── .gitlab-ci.yml          # CI/CD pipeline definition
```

---

## Labeling Convention

All GCP resources are labeled following the Manitou standard via the `labels` module:

| Label          | Example Value      | Source                   |
|----------------|--------------------|--------------------------|
| `environment`  | `dev`, `rec`, `prd`| `var.environment`        |
| `project`      | `sri`              | `var.project_name`       |
| `team`         | `supply-chain`     | `var.team`               |
| `managed_by`   | `terraform`        | Static                   |
| `domain`       | `supply-chain`     | Manitou org standard     |
| `owner`        | `b-prigent`        | `var.owner`              |
| `region`       | `w1`               | Derived from `var.region`|
| `lifecycle`    | `dev`, `rec`, `prd`| `var.environment`        |

---

## Security

| Measure                    | Implementation                                                         |
|----------------------------|------------------------------------------------------------------------|
| Private networking         | Cloud SQL private IP only, VPC Access connector for Cloud Run          |
| Vertex AI exclusive        | No external LLM APIs from production infrastructure                   |
| Least-privilege IAM        | Resource-level IAM bindings, Owner/Editor roles blocked by validation  |
| Secrets management         | All credentials in Secret Manager, zero secrets in code or git history |
| Encryption                 | Server-side encryption (GMEK) on all storage                          |
| Audit logging              | Cloud Audit Logs enabled, long-term archival to GCS                   |
| Terraform state            | Encrypted, versioned GCS bucket with restricted access                |
| API management             | All GCP APIs activated and tracked via Terraform                      |

---

## Git Workflow

This project uses **GitFlow** branch management:

| Branch               | Purpose                                  | Protection                    |
|----------------------|------------------------------------------|-------------------------------|
| `main`               | Production-ready code                   | No push, MR required, pipeline must pass |
| `develop`            | Integration branch                      | No push, MR required, pipeline must pass |
| `feature/<name>`     | Working branches per task               | No protection                 |
| `fix/<name>`         | Bug fixes                               | No protection                 |
| `hotfix/<name>`      | Critical fixes from main                | No protection                 |

**Merge order:** `feature/*` --> `develop` --> `main`. Never skip `develop`.

---

## CI/CD Pipeline

| Stage      | Jobs                           | Trigger                     |
|------------|--------------------------------|-----------------------------|
| `validate` | fmt check, validate (dev/rec/prd) | MR, develop, main, feature/* |
| `security` | gitleaks secret scan           | MR, develop, main, feature/* |
| `plan`     | terraform plan (per env)       | develop (dev/rec), main (prd) |
| `apply`    | terraform apply (manual)       | develop (dev/rec), main (prd) |
| `notify`   | Pipeline status notification   | develop, main                |

> `plan` and `apply` stages require `GOOGLE_CREDENTIALS` CI/CD variable (GCP service account key).

---

## Documentation

| Document                                                          | Content                              |
|-------------------------------------------------------------------|--------------------------------------|
| [`docs/local-deployment-guide.md`](docs/local-deployment-guide.md)| Complete local deployment procedure  |
| [`docs/architecture-overview.md`](docs/architecture-overview.md)  | Service diagrams, network topology   |
| [`docs/provisioning-runbook.md`](docs/provisioning-runbook.md)    | Step-by-step deployment and teardown |
| [`docs/state-backend-bootstrap.md`](docs/state-backend-bootstrap.md) | GCS state bucket creation        |
| [`docs/troubleshooting-guide.md`](docs/troubleshooting-guide.md) | Common issues and resolutions        |
| [`docs/git-workflow.md`](docs/git-workflow.md)                    | Branch strategy and commit rules     |

---

## Contributing

1. Create a feature branch from `develop`: `git checkout -b feature/<name> develop`
2. Follow conventions defined in `CLAUDE.md`.
3. Run pre-commit checks: `terraform fmt -check -recursive && terraform validate`
4. Commit with descriptive English messages (imperative mood).
5. Push and submit a merge request into `develop`.
6. Production changes require full integration validation before merging `develop` into `main`.
