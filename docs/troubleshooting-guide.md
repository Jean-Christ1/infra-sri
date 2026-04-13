# Troubleshooting Guide

## Common Issues

### Terraform init fails with backend error

**Symptom:** `Error: Failed to get existing workspaces`

**Cause:** State bucket does not exist or credentials lack access.

**Fix:**
1. Verify the bucket exists: `gsutil ls gs://mtu-sri-<env>-tfstate/`
2. Check IAM permissions on the bucket
3. Follow `docs/state-backend-bootstrap.md` to create the bucket

### API not enabled error

**Symptom:** `Error 403: <API> has not been enabled on project`

**Cause:** The `project-apis` module has not been applied yet, or the API activation is still propagating.

**Fix:**
1. Run `terraform apply` targeting the APIs module first: `terraform apply -target=module.project_apis`
2. Wait 1-2 minutes for API activation to propagate
3. Re-run the full apply

### Cloud SQL connection refused from Cloud Run

**Symptom:** Cloud Run cannot connect to Cloud SQL on private IP.

**Cause:** VPC connector not ready, or firewall rules not applied.

**Fix:**
1. Verify VPC connector status: `gcloud compute networks vpc-access connectors describe <name> --region=<region>`
2. Check firewall rules allow port 5432 from connector CIDR
3. Ensure Cloud Run service uses the correct VPC connector
4. Verify Cloud SQL has private IP enabled (no public IP)

### Terraform state lock error

**Symptom:** `Error: Error locking state`

**Cause:** A previous Terraform operation did not release the lock (crash, timeout).

**Fix:**
1. Identify the lock holder from the error message
2. If the lock is stale: `terraform force-unlock <LOCK_ID>`
3. Verify no other operation is running before unlocking

### Secret Manager access denied

**Symptom:** `Error 403: Permission denied on secret`

**Cause:** Service account lacks `secretmanager.secretAccessor` role.

**Fix:**
1. Verify the IAM module has been applied
2. Check the service account email matches the one configured in Cloud Run
3. Verify the secret IAM binding exists: `gcloud secrets get-iam-policy <secret-id>`

### Cloud Scheduler job fails

**Symptom:** Scheduler job shows FAILED status.

**Cause:** OIDC token configuration or Cloud Run URL mismatch.

**Fix:**
1. Verify the target URI matches Cloud Run service URL
2. Check the scheduler SA has `roles/run.invoker`
3. Review Cloud Run ingress settings (must accept internal traffic)
4. Check Cloud Scheduler logs for detailed error

### Terraform plan shows unexpected destroys

**Symptom:** `terraform plan` shows resources being destroyed and recreated.

**Cause:** Naming convention changed, or resource configuration drift.

**Fix:**
1. Review which resources are being destroyed
2. If naming changed: this is expected, apply carefully
3. If drift: investigate manual changes in GCP Console
4. Use `terraform state show <resource>` to compare state with configuration
