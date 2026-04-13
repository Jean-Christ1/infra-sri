# IAM Module

Creates service accounts with least-privilege IAM role bindings for the SRI project. Uses `google_project_iam_member` (additive) exclusively — never `google_project_iam_binding`.

## Usage

```hcl
module "iam" {
  source = "../../modules/iam"

  project_id    = var.project_id
  naming_prefix = local.naming_prefix

  service_accounts = {
    app = {
      display_name = "SRI Application Service Account"
      description  = "Used by Cloud Run to access Cloud SQL, Secret Manager, Vertex AI"
      roles = [
        "roles/cloudsql.client",
        "roles/secretmanager.secretAccessor",
        "roles/aiplatform.user",
        "roles/logging.logWriter",
        "roles/storage.objectViewer",
      ]
    }
    deploy = {
      display_name = "SRI CI/CD Deployment Service Account"
      description  = "Used by CI/CD pipeline to build and deploy containers"
      roles = [
        "roles/artifactregistry.writer",
        "roles/run.admin",
        "roles/iam.serviceAccountUser",
      ]
    }
    scheduler = {
      display_name = "SRI Cloud Scheduler Service Account"
      description  = "Used by Cloud Scheduler to invoke Cloud Run"
      roles = [
        "roles/run.invoker",
      ]
    }
  }
}
```

## Variables

| Name              | Description                                        | Type                | Required |
|-------------------|----------------------------------------------------|---------------------|----------|
| project_id        | GCP project ID                                     | string              | yes      |
| naming_prefix     | Prefix for resource naming                         | string              | yes      |
| service_accounts  | Map of service accounts with roles                 | map(object)         | yes      |

## Outputs

| Name                    | Description                                   |
|-------------------------|-----------------------------------------------|
| service_account_emails  | Map of SA keys to their email addresses       |
| service_account_ids     | Map of SA keys to their unique IDs            |
