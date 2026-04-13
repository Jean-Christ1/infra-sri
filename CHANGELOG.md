# Changelog

All notable changes to the SRI infrastructure project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-04-13

### Added

- Project scaffolding with modular Terraform architecture
- Remote state backend configuration (GCS per environment)
- **project-apis** module: GCP API activation
- **networking** module: VPC, subnet, Serverless VPC Access connector, firewall rules
- **iam** module: Service accounts (app, deploy, scheduler) with least-privilege roles
- **secrets** module: Secret Manager entries for 6 application secrets
- **database** module: Cloud SQL PostgreSQL 15+ with private IP, backups, query insights
- **storage** module: 3 GCS buckets (data-raw, artifacts, logs-archive) with lifecycle policies
- **registry** module: Artifact Registry Docker repository with cleanup policy
- **compute** module: Cloud Run v2 service with VPC connector and secret injection
- **scheduler** module: Cloud Scheduler daily batch trigger with OIDC authentication
- **logging** module: Log sink to GCS archive bucket
- **monitoring** module: Alert policies for Cloud Run errors and Cloud SQL CPU
- Environment configurations for dev, rec, and prd
- GitLab CI/CD pipeline (validate, security, plan, apply, notify stages)
- Pre-commit hooks (terraform fmt, validate, gitleaks, trailing whitespace)
- Merge request template
- Architecture documentation, provisioning runbook, troubleshooting guide
- Helper scripts (validate, plan, apply, destroy)
