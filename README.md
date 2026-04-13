# infra-sri — Infrastructure as Code for Supplier Risk Intelligence

**Author:** Armand Amoussou
**IaC Tool:** Terraform | **Cloud:** Google Cloud Platform | **Status:** In Development

---

## Overview

This repository contains the Terraform code for provisioning and managing all Google Cloud Platform resources required by the **Supplier Risk Intelligence (SRI)** application. SRI is a multi-agent AI platform that monitors and scores supplier risk across 10 dimensions using real-time data collection, LLM-based analysis (Vertex AI / Gemini), and deterministic scoring.

The infrastructure supports three isolated environments (development, acceptance testing, production) and follows Infrastructure as Code best practices: modular design, remote state, least-privilege security, and full reproducibility.

Requirements are defined in `CDC_Deploiement_Infra_GCP_SRI_the client.docx`.

---

## Architecture

### Module Catalog

| Module | GCP Service(s) | Purpose | Priority |
|--------|----------------|---------|----------|
| `project-apis` | Service Usage API | Enable required GCP APIs | P0 |
| `networking` | VPC, Subnets, VPC Access, Firewall | Network foundation and private connectivity | P0 |
| `iam` | Service Accounts, IAM | Identity and access management | P0 |
| `secrets` | Secret Manager | Centralized secrets (structure only, no values) | P0 |
| `database` | Cloud SQL PostgreSQL | Transactional data storage | P0 |
| `storage` | Cloud Storage (GCS) | Object storage (raw data, artifacts, log archive) | P0 |
| `registry` | Artifact Registry | Docker container image registry | P0 |
| `compute` | Cloud Run | Serverless application hosting | P0 |
| `scheduler` | Cloud Scheduler | Daily batch trigger | P1 |
| `logging` | Cloud Logging | Log routing, filtering, archival | P1 |
| `monitoring` | Cloud Monitoring | Dashboards, alerts, notifications | P2 |

### Provisioning Order

```
1. project-apis     (no dependencies)
2. networking        → depends on: project-apis
3. iam               → depends on: project-apis
4. secrets           → depends on: project-apis, iam
5. database          → depends on: project-apis, networking, iam
6. storage           → depends on: project-apis, iam
7. registry          → depends on: project-apis, iam
8. compute           → depends on: all above
9. scheduler         → depends on: project-apis, iam, compute
10. logging          → depends on: project-apis, storage
11. monitoring       → depends on: project-apis
```

### Environments

| Environment | Purpose | Sizing | Managed By |
|------------|---------|--------|------------|
| `dev` | Development and integration testing | Minimal | the development team |
| `rec` | Functional validation (Sourcing, Suppliers) | Production-equivalent | the client |
| `prd` | Daily production scoring (20 suppliers) | Full target | the client |

---

## Prerequisites

Before deploying, ensure:

1. **GCP Project** created with billing enabled (provided by the client).
2. **Terraform** >= 1.5.0 installed locally.
3. **gcloud CLI** authenticated with appropriate permissions.
4. **Git** for version control.
5. **State backend** bootstrapped (see `docs/provisioning-runbook.md`).

### Pending Client Decisions

| Item | Owner | Status |
|------|-------|--------|
| GCP Project IDs per environment | the client (Data Platform) | Pending |
| GCP region | the development team / the client joint decision | Pending |
| Naming conventions (IAM, resources) | the client (Alexandre Marcy) | Pending |
| VPC and IP ranges | the client (Data Platform) | Pending |
| Azure DevOps access | the client (Alexandre Marcy) | Pending |

---

## Quick Start

```bash
# Clone the repository
git clone https://gitlab.com/llm-ai-agents-agentic-ai/infra-sri.git
cd infra-sri

# Initialize Terraform for dev environment
cd environments/dev
terraform init

# Review the execution plan
terraform plan -out=tfplan

# Apply (after review)
terraform apply tfplan
```

---

## Directory Structure

```
infra-sri/
├── modules/                # Reusable Terraform modules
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
│   └── monitoring/         # Dashboards and alerts
├── environments/           # Per-environment configurations
│   ├── dev/                # Development
│   ├── rec/                # Acceptance testing (Recette)
│   └── prd/                # Production
├── docs/                   # Architecture and operational documentation
├── scripts/                # Helper scripts (validate, plan, apply, destroy)
├── .claude/                # Claude Code configuration
├── .prompte-pro/           # Step-by-step implementation prompts
├── CDC_Deploiement_Infra_GCP_SRI_the client.docx  # Requirements specification
├── CLAUDE.md               # Project conventions for Claude AI assistant
└── README.md               # This file
```

---

## Security

This infrastructure enforces the following security measures:

- **Private networking:** Cloud SQL uses private IP only, accessible via Serverless VPC Access connector. No public IP exposure on any data service.
- **Vertex AI exclusive:** Only Vertex AI (Gemini) is authorized for LLM calls. No external LLM API access from production.
- **Least-privilege IAM:** Dedicated service accounts per workload with minimal required roles. No Owner or Editor roles on any service account.
- **Secrets management:** All credentials stored in Secret Manager. No secrets in Terraform code, state, or git history.
- **Encryption:** Server-side encryption (GMEK) on all storage. CMEK available if required by the client.
- **Audit logging:** Cloud Audit Logs enabled for all services with long-term archival.
- **Terraform state:** Stored in encrypted, versioned GCS bucket with restricted access.

---

## Operations

Operational documentation is in the `docs/` directory:

- `docs/provisioning-runbook.md` — Step-by-step deployment and teardown procedures.
- `docs/architecture-overview.md` — Service diagrams, network topology, data flow.
- `docs/troubleshooting-guide.md` — Common issues and resolutions.

---

## Git Workflow

This project uses **GitFlow** branch management:

```
main          ← Production-ready, protected
  └── develop ← Integration branch, always working
        └── feature/<name> ← Working branches per module/task
```

**Branch rules:**
- `main` and `develop` are persistent branches, created at project initialization.
- All work happens on `feature/<name>` branches created from `develop`.
- Feature branches merge into `develop` via merge request after verification.
- `develop` merges into `main` only after full integration validation.

## Contributing

1. Create a feature branch from `develop` (not `main`).
2. Make changes following the conventions in `CLAUDE.md`.
3. Run pre-commit checks: `terraform fmt -check -recursive` and `terraform validate`.
4. Commit with descriptive English messages (imperative mood).
5. Push feature branch and submit a merge request into `develop`.
6. Changes to production environment require explicit approval before merging `develop` into `main`.

---

## Authorship

This project is authored by **Armand Amoussou**. AI assistance (Claude) was used as a development tool under human supervision.
