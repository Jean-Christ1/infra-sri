# Provisioning Runbook

## Prerequisites

1. **GCP project** created with billing enabled
2. **Terraform** >= 1.5.0 installed
3. **gcloud CLI** authenticated with sufficient IAM permissions
4. **State bucket** bootstrapped (see [state-backend-bootstrap.md](state-backend-bootstrap.md))
5. **Region** validated with client (default: europe-west1)

## Bootstrap Procedure

### 1. Clone the repository

```bash
git clone <repository-url>
cd infra-sri
```

### 2. Bootstrap state buckets

Follow the instructions in `docs/state-backend-bootstrap.md` to create GCS buckets for each environment.

### 3. Initialize Terraform

```bash
cd environments/dev
terraform init
```

### 4. Review the plan

```bash
terraform plan -var-file=terraform.tfvars
```

Review the output carefully. Verify:
- No unexpected resource deletions
- Correct resource names following the naming convention
- Correct region and sizing

### 5. Apply

```bash
terraform apply -var-file=terraform.tfvars
```

Type `yes` when prompted. Wait for completion.

### 6. Populate secrets

After the infrastructure is provisioned, populate Secret Manager entries:

```bash
echo -n "actual_value" | gcloud secrets versions add mtu-sri-dev-db-host --data-file=-
echo -n "actual_value" | gcloud secrets versions add mtu-sri-dev-db-user --data-file=-
echo -n "actual_value" | gcloud secrets versions add mtu-sri-dev-db-password --data-file=-
echo -n "actual_value" | gcloud secrets versions add mtu-sri-dev-db-name --data-file=-
echo -n "actual_value" | gcloud secrets versions add mtu-sri-dev-app-secret-key --data-file=-
echo -n "actual_value" | gcloud secrets versions add mtu-sri-dev-news-api-key --data-file=-
```

### 7. Deploy the application

Push a Docker image to Artifact Registry and update the Cloud Run service:

```bash
docker build -t europe-west1-docker.pkg.dev/<PROJECT_ID>/mtu-sri-dev-ar-docker/sri-api:latest .
docker push europe-west1-docker.pkg.dev/<PROJECT_ID>/mtu-sri-dev-ar-docker/sri-api:latest
gcloud run deploy mtu-sri-dev-run-api --image=<IMAGE_URL> --region=europe-west1
```

## Teardown Procedure

### 1. Disable deletion protection (if enabled)

For rec/prd environments, temporarily disable deletion protection on Cloud SQL:

```bash
cd environments/prd
terraform apply -var-file=terraform.tfvars -var="deletion_protection=false"
```

### 2. Destroy all resources

```bash
terraform destroy -var-file=terraform.tfvars
```

### 3. Clean up state bucket (optional)

```bash
gsutil rm -r gs://mtu-sri-dev-tfstate/
```

## Environment Promotion

1. Deploy and test in **dev**
2. Promote to **rec** by applying `environments/rec/`
3. Client validates in rec
4. Promote to **prd** by applying `environments/prd/`

Each environment is fully independent — promotion means applying the same module code with different variable values.
