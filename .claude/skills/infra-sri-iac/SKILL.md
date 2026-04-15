---
name: infra-sri-iac
description: |
  Infrastructure as Code skill for the Supplier Risk Intelligence (SRI) project on GCP.
  Covers Terraform module creation, multi-environment deployment (dev/rec/prd),
  GCP service provisioning (Cloud Run, Cloud SQL, Artifact Registry, Secret Manager,
  Vertex AI, IAM, VPC, Cloud Scheduler, Logging, Monitoring), security hardening,
  and compliance with the client standards. Triggers on any IaC, Terraform, GCP,
  infrastructure, deployment, or provisioning task within this project.
allowed-tools: ["Read", "Edit", "Write", "Bash", "Glob", "Grep", "Agent"]
---

# Skill: infra-sri-iac — Terraform GCP Infrastructure for SRI

## Context

This skill provides expert guidance for building and maintaining the Terraform infrastructure
that provisions all GCP resources required by the Supplier Risk Intelligence (SRI) application
for the client.

## Reference Architecture

The CDC (Cahier des Charges) is the single source of truth for requirements:
`CDC_Deploiement_Infra_GCP_SRI_Manitou.docx` at project root.

## Module Catalog

The following 11 Terraform modules must be implemented:

| Module | GCP Resources | Priority |
|--------|--------------|----------|
| `project-apis` | API activation | P0 — Foundation |
| `networking` | VPC, subnet, VPC Access connector, firewall | P0 — Foundation |
| `iam` | Service Accounts, role bindings | P0 — Foundation |
| `database` | Cloud SQL PostgreSQL, database, user, config | P0 — Core |
| `secrets` | Secret Manager entries | P0 — Core |
| `storage` | GCS buckets with lifecycle policies | P0 — Core |
| `registry` | Artifact Registry (Docker) | P0 — Core |
| `compute` | Cloud Run service, config, env vars | P0 — Core |
| `scheduler` | Cloud Scheduler job | P1 — Recommended |
| `logging` | Log sinks, filters, archive bucket | P1 — Recommended |
| `monitoring` | Dashboards, alert policies, notification channels | P2 — Optional MVP |

## Module Standard Template

Every module MUST follow this structure:

```
module-name/
├── main.tf           # Resource definitions
├── variables.tf      # Input variables (all documented, typed, validated)
├── outputs.tf        # Output values (all documented)
├── versions.tf       # Terraform and provider version constraints
└── README.md         # Usage documentation with examples
```

## Key Technical Constraints

1. **Terraform >= 1.5.0** with google provider >= 5.0.0
2. **for_each only** — never count
3. **No hardcoded values** in modules — everything via variables
4. **IAM additive only** — `google_project_iam_member`, never `google_project_iam_binding`
5. **Private networking** — Cloud SQL private IP, Serverless VPC Access
6. **Deletion protection** on stateful resources (Cloud SQL, GCS)
7. **Labels mandatory** on every resource: environment, project, team, managed_by
8. **Naming via variables** — client convention pending, use `{org}-{project}-{env}-{service}-{resource}` pattern

## Environment Configuration Pattern

```
environments/
├── dev/
│   ├── main.tf          # Module calls
│   ├── backend.tf       # GCS remote state
│   ├── providers.tf     # Google provider config
│   ├── variables.tf     # Environment-specific variable declarations
│   ├── terraform.tfvars # Environment-specific values
│   └── outputs.tf       # Root outputs
├── rec/                 # Same structure, different values
└── prd/                 # Same structure, production values
```

## Security Checklist

Before any deployment, verify:

- [ ] No secrets in Terraform files or state accessible publicly
- [ ] Cloud SQL uses private IP only (no public IP)
- [ ] Service accounts follow least-privilege (no Owner/Editor)
- [ ] Terraform state in encrypted GCS bucket with restricted access
- [ ] Vertex AI API enabled (exclusive LLM platform)
- [ ] No external LLM API access from infrastructure
- [ ] Firewall rules restrict ingress to necessary ports only
- [ ] HTTPS (443) only for external egress
- [ ] Audit logging enabled for all services

## Authorship Rule

All file headers, documentation, and commit messages must attribute authorship to
**Armand Amoussou** (GitLab: Armand_isds2021, Email: kouassiarmand.amoussou@gmail.com). Claude is an assistant only — never the author.
