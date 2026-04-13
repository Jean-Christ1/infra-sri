# Terraform State Backend Bootstrap Guide

## Overview

Each environment stores its Terraform state in a dedicated GCS bucket with versioning, encryption, and access control enabled. These buckets must be created **before** running `terraform init` in any environment.

## Prerequisites

- `gcloud` CLI installed and authenticated
- Appropriate IAM permissions to create GCS buckets in the target project
- The target GCP project must exist with billing enabled

## Bootstrap Procedure

Run the following commands for each environment. Replace `<ENV>` with `dev`, `rec`, or `prd` and `<PROJECT_ID>` with the corresponding GCP project ID.

### Step 1: Set the active project

```bash
gcloud config set project <PROJECT_ID>
```

### Step 2: Create the state bucket

```bash
gsutil mb -p <PROJECT_ID> \
  -l europe-west1 \
  -b on \
  gs://mtu-sri-<ENV>-tfstate/
```

### Step 3: Enable versioning

```bash
gsutil versioning set on gs://mtu-sri-<ENV>-tfstate/
```

### Step 4: Apply lifecycle rule (optional, recommended)

Create a lifecycle configuration to limit the number of noncurrent versions:

```json
{
  "rule": [
    {
      "action": {"type": "Delete"},
      "condition": {"numNewerVersions": 10}
    }
  ]
}
```

```bash
gsutil lifecycle set lifecycle.json gs://mtu-sri-<ENV>-tfstate/
```

### Step 5: Restrict access

Ensure only the Terraform service account and designated administrators have access:

```bash
gsutil iam ch serviceAccount:<TERRAFORM_SA>@<PROJECT_ID>.iam.gserviceaccount.com:objectAdmin \
  gs://mtu-sri-<ENV>-tfstate/
```

## Bucket Naming Convention

| Environment | Bucket Name            | GCP Project       |
|-------------|------------------------|--------------------|
| dev         | `mtu-sri-dev-tfstate`  | `manitou-sri-dev`  |
| rec         | `mtu-sri-rec-tfstate`  | `manitou-sri-rec`  |
| prd         | `mtu-sri-prd-tfstate`  | `manitou-sri-prd`  |

## Security Notes

- Buckets use uniform bucket-level access (no ACLs)
- Google-managed encryption keys (GMEK) are used by default
- Versioning allows state rollback in case of corruption
- State locking is handled natively by the GCS backend
