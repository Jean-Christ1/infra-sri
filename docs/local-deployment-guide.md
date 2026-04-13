# Local Deployment Guide — SRI Infrastructure

Author: Armand Amoussou

---

## 1. Prerequisites

| Tool | Minimum Version | Purpose |
|------|----------------|---------|
| Terraform | >= 1.5.0 | Infrastructure as Code provisioning |
| gcloud CLI | latest | GCP authentication and resource management |
| Git | any recent | Repository cloning and version control |
| GCP Project | — | A project with billing enabled and Owner/Editor role |

Verify your local setup:

```bash
terraform version
gcloud version
git --version
```

---

## 2. GCP Projects

| Environment | GCP Project ID | Purpose |
|-------------|---------------|---------|
| dev | `man-prj-sri-np` | Development and integration testing |
| rec | `man-prj-sri-np` | Acceptance testing (same project as dev) |
| prd | `man-prj-sri-p` | Production |

> Dev and rec share the same GCP project (`man-prj-sri-np`) but use separate Terraform state files and distinct resource naming prefixes (`man-sri-dev-*` vs `man-sri-rec-*`).

---

## 3. Authentication

No JSON credential file is needed for local deployments. Terraform uses Application Default Credentials (ADC) automatically.

```bash
# Step 1: Authenticate your Google account
gcloud auth login

# Step 2: Set up Application Default Credentials for Terraform
gcloud auth application-default login

# Step 3: Set the active project (use man-prj-sri-p for prd)
gcloud config set project man-prj-sri-np
```

After these commands, Terraform's `google` provider discovers credentials via ADC without any explicit key configuration.

---

## 4. State Backend Bootstrap

The GCS buckets that store Terraform state must exist **before** running `terraform init`. Create them once per environment.

### Example for dev

```bash
gcloud storage buckets create gs://mtu-sri-dev-tfstate \
  --project=man-prj-sri-np \
  --location=europe-west1 \
  --uniform-bucket-level-access

gcloud storage buckets update gs://mtu-sri-dev-tfstate --versioning
```

### All state buckets

| Environment | Bucket Name | GCP Project |
|-------------|------------|-------------|
| dev | `mtu-sri-dev-tfstate` | `man-prj-sri-np` |
| rec | `man-sri-rec-tfstate` | `man-prj-sri-np` |
| prd | `man-sri-prd-tfstate` | `man-prj-sri-p` |

Versioning is required on all buckets to allow state rollback in case of corruption.

---

## 5. Required GCP APIs

Terraform activates these APIs automatically via the `project-apis` module. However, `compute.googleapis.com` and `iam.googleapis.com` may need to be pre-enabled for the first run.

| # | API Service | Service Name | Required By |
|---|------------|-------------|-------------|
| 1 | Compute Engine | `compute.googleapis.com` | networking (VPC, subnets, firewall) |
| 2 | Serverless VPC Access | `vpcaccess.googleapis.com` | networking (VPC connector) |
| 3 | IAM | `iam.googleapis.com` | iam (service accounts) |
| 4 | Cloud SQL Admin | `sqladmin.googleapis.com` | database (PostgreSQL) |
| 5 | Secret Manager | `secretmanager.googleapis.com` | secrets |
| 6 | Cloud Run | `run.googleapis.com` | compute (Cloud Run service) |
| 7 | Artifact Registry | `artifactregistry.googleapis.com` | registry (Docker images) |
| 8 | Cloud Logging | `logging.googleapis.com` | logging (log sink) |
| 9 | Cloud Monitoring | `monitoring.googleapis.com` | monitoring (alerts) |
| 10 | Cloud Scheduler | `cloudscheduler.googleapis.com` | scheduler (batch trigger) |
| 11 | Cloud Storage | `storage.googleapis.com` | storage (GCS buckets) |
| 12 | Vertex AI | `aiplatform.googleapis.com` | compute (Gemini model access) |

### One-liner to pre-enable all APIs

```bash
gcloud services enable \
  compute.googleapis.com \
  vpcaccess.googleapis.com \
  iam.googleapis.com \
  sqladmin.googleapis.com \
  secretmanager.googleapis.com \
  run.googleapis.com \
  artifactregistry.googleapis.com \
  logging.googleapis.com \
  monitoring.googleapis.com \
  cloudscheduler.googleapis.com \
  storage.googleapis.com \
  aiplatform.googleapis.com
```

---

## 6. Deployment Steps

### Deploy the dev environment

```bash
cd environments/dev

# Initialize providers and state backend
terraform init

# Preview changes
terraform plan -var-file=terraform.tfvars

# Apply (type "yes" when prompted)
terraform apply -var-file=terraform.tfvars
```

### Deploy another environment

Replace `dev` with `rec` or `prd`:

```bash
cd environments/rec   # or environments/prd
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

> For `prd`, ensure you switch the active project first: `gcloud config set project man-prj-sri-p`

---

## 7. Resource Provisioning Order

Terraform handles dependency ordering automatically via `depends_on` blocks. The table below shows the logical sequence.

| Order | Module | Key Resources | Dependencies |
|-------|--------|--------------|--------------|
| 1 | `project-apis` | API enablement | none |
| 2 | `networking` | VPC, subnet, VPC connector, firewall | project-apis |
| 3 | `iam` | Service accounts (app, deploy, scheduler) | project-apis |
| 4 | `secrets` | Secret Manager entries (6 secrets) | iam |
| 5 | `database` | Cloud SQL PostgreSQL (private IP) | networking, iam |
| 6 | `storage` | GCS buckets (3 buckets) | project-apis |
| 7 | `registry` | Artifact Registry (Docker) | project-apis |
| 8 | `compute` | Cloud Run service | networking, iam, secrets, database, storage, registry |
| 9 | `scheduler` | Cloud Scheduler job | compute |
| 10 | `logging` | Log sink to GCS archive bucket | storage |
| 11 | `monitoring` | Alert policies and notification channels | compute |

---

## 8. Post-Deployment Tasks

### Retrieve provisioned resource details

```bash
cd environments/dev
terraform output
```

### Populate secrets

Secret Manager entries are created empty by Terraform. Populate them manually:

```bash
echo -n "<db-host-ip>" | gcloud secrets versions add mtu-sri-dev-db-host --data-file=-
echo -n "<db-user>"    | gcloud secrets versions add mtu-sri-dev-db-user --data-file=-
echo -n "<db-password>" | gcloud secrets versions add mtu-sri-dev-db-password --data-file=-
echo -n "<db-name>"    | gcloud secrets versions add mtu-sri-dev-db-name --data-file=-
echo -n "<app-key>"    | gcloud secrets versions add mtu-sri-dev-app-secret-key --data-file=-
echo -n "<news-api>"   | gcloud secrets versions add mtu-sri-dev-news-api-key --data-file=-
```

### Push a Docker image

```bash
docker build -t europe-west1-docker.pkg.dev/man-prj-sri-np/man-sri-dev-ar-docker/sri-api:latest .
docker push europe-west1-docker.pkg.dev/man-prj-sri-np/man-sri-dev-ar-docker/sri-api:latest
```

---

## 9. Teardown

### Option A: Direct Terraform destroy

```bash
cd environments/dev
terraform destroy -var-file=terraform.tfvars
```

For environments with deletion protection (rec, prd), disable it first:

```bash
terraform apply -var-file=terraform.tfvars -var="deletion_protection=false"
terraform destroy -var-file=terraform.tfvars
```

### Option B: Helper script

```bash
./scripts/destroy.sh dev
```

### Clean up state bucket (optional)

```bash
gcloud storage rm -r gs://mtu-sri-dev-tfstate/
```

---

## 10. Cost Estimation (Dev Environment)

Approximate monthly costs for the dev environment with minimal sizing.

| Resource | Spec | Estimated Cost (USD/month) |
|----------|------|---------------------------|
| Cloud SQL PostgreSQL | db-f1-micro, 10 GB SSD | ~10 |
| Cloud Run | 1 vCPU, 512 Mi, minimal traffic | ~0 (free tier) |
| VPC Connector | e2-micro, min 2 instances | ~7 |
| Cloud Storage (3 buckets) | < 1 GB total | ~0 |
| Artifact Registry | < 1 GB images | ~0 |
| Secret Manager (6 secrets) | < 10k accesses | ~0 |
| Cloud Scheduler (1 job) | 1 daily invocation | ~0 |
| Cloud Logging + Monitoring | Low volume | ~0 |
| Vertex AI (Gemini) | Pay per request | variable |
| **Total (excl. Vertex AI)** | | **~17** |

> Vertex AI costs depend on usage volume. Dev environments typically cost < $5/month with light testing.

---

## 11. Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `Error 403: Access Not Configured` | API not enabled on the project | Run the one-liner from section 5 to enable all APIs |
| `Error creating Backend: googleapi: 409` | State bucket already exists | Safe to ignore; run `terraform init` normally |
| `Serverless VPC Access connector in use` | Connector still bound to Cloud Run | Destroy compute module first, then networking |
| `google_sql_database_instance deletion_protection` | Deletion protection is enabled | Set `deletion_protection = false` and apply before destroy |
| `Error 403: The caller does not have permission` | ADC not configured or expired | Re-run `gcloud auth application-default login` |
| `Backend initialization required` | State bucket does not exist | Follow section 4 to create the bucket |
| `Error waiting for API enable` | API activation timeout | Retry `terraform apply`; some APIs take up to 10 minutes |
| `Quota exceeded for VPC connectors` | Max connectors per region reached | Delete unused connectors or request quota increase |
| `terraform plan` shows unexpected drift | Manual changes in GCP Console | Run `terraform apply` to reconcile, or import the resource |
