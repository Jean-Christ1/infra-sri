# Bootstrap — Terraform State Backend

One-time setup to create the GCS buckets used as Terraform remote state backends and enable prerequisite APIs.

## Why a Separate Bootstrap?

Terraform needs a backend (GCS bucket) to store its state. But the bucket must exist before `terraform init` can run. This creates a chicken-and-egg problem. The bootstrap solves it by using a **local backend** to create the remote state buckets.

## What It Creates

| Resource                   | Purpose                              | Project          |
|----------------------------|--------------------------------------|------------------|
| `mtu-sri-dev-tfstate`      | Terraform state bucket for dev       | `man-prj-sri-np` |
| `man-sri-rec-tfstate`      | Terraform state bucket for rec       | `man-prj-sri-np` |
| `man-sri-prd-tfstate`      | Terraform state bucket for prd       | `man-prj-sri-p`  |
| `iam.googleapis.com` API   | IAM API activation (prerequisite)    | Both projects    |

All buckets are created with:
- Versioning enabled (state history preservation)
- Uniform bucket-level access (no ACLs)
- Public access prevention enforced
- Lifecycle rule: keep max 10 state versions
- Labels following Manitou convention

## Prerequisites

1. `gcloud auth application-default login` (local authentication)
2. Sufficient IAM permissions on both GCP projects (`roles/storage.admin`)

## Usage

```bash
cd bootstrap
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

## State File

The bootstrap uses a **local backend** (state file stored in `bootstrap/terraform.tfstate`). This file is in `.gitignore` and must not be committed. It is safe to lose — the bootstrap can be re-run (Terraform will detect existing buckets and import them).

## After Bootstrap

Once the buckets exist, proceed with the main infrastructure deployment:

```bash
cd ../environments/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```
