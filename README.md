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
├── docs/                   # Architecture and operational documentation
├── scripts/                # Helper scripts (validate, plan, apply, destroy)
└── .gitlab-ci.yml          # CI/CD pipeline definition
```

---

## Labeling Convention

All GCP resources are labeled following the Manitou standard:

| Label          | Example Value      | Source                   |
|----------------|--------------------|--------------------------|
| `environment`  | `dev`, `rec`, `prd`| `var.environment`        |
| `project`      | `sri`              | `var.project_name`       |
| `team`         | `supply-chain`     | `var.team`               |
| `managed_by`   | `terraform`        | Static                   |
| `domain`       | `supply-chain`     | Manitou org standard     |
| `owner`        | `b-prigent`        | Project owner            |
| `region`       | `ew1`              | Manitou region code      |
| `lifecycle`    | `dev`, `rec`, `prd`| `var.environment`        |

---

## Security

| Measure                    | Implementation                                                         |
|----------------------------|------------------------------------------------------------------------|
| Private networking         | Cloud SQL private IP only, VPC Access connector for Cloud Run          |
| Vertex AI exclusive        | No external LLM APIs from production infrastructure                   |
| Least-privilege IAM        | Dedicated SAs per workload, Owner/Editor roles blocked by validation   |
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
