# Changelog

All notable changes to the SRI infrastructure project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.4.0] - 2026-04-13

### Added

- **5 new operational prompts:**
  - `AUDIT-COMPLET.md` — full project audit with per-module progress %, scored on 14 criteria per module
  - `DEBUG-ET-FIX.md` — systematic bug hunting across terraform validation, code consistency, security, CI/CD
  - `CODE-REVIEW.md` — professional code review scoring each module /100 across 6 dimensions
  - `CONTRE-EXPERTISE.md` — adversarial independent verification to catch hallucinations and false validations
  - `AUDIT-CICD.md` — pipeline analysis with job-by-job verification and 5-scenario simulation
- `COMMANDS-REFERENCE.md` — master reference with 15 scenarios and exact chat phrases to copy-paste
- `.trello/product-backlog/` — input queue for ongoing demands, auto-processed to Trello Backlog cards
- Combined scenario commands (audit→fix→review→sync in one shot)
- Skills coverage verification (14 essential skills confirmed in claude-skills-kit)

### Changed

- 00-index.md updated with Mode C (operational prompts) table and supporting system reference
- CLAUDE.md project structure updated to reflect new prompt files and product-backlog folder
- `.trello/config.json` updated with `product_backlog` configuration
- `.trello/TRELLO-SYNC.md` updated with product backlog intake protocol

---

## [1.3.0] - 2026-04-13

### Added

- `RESUME-EXECUTION.md` — continuation prompt for all sessions after the first run
  - Phase R0: deep audit (git state, file system, terraform validation, requirements cross-reference, structured state report)
  - Phase R1: fix critical issues before any new work
  - Phase R2: resume implementation with decision logic (skip COMPLET, fix PARTIEL, create MANQUANT)
  - Phase R3: quality improvement pass (code quality, documentation, security review)
  - Phase R4: update .ops/ tracking, CHANGELOG, and Trello sync
- Mode A-bis in 00-index.md documenting RESUME-EXECUTION as the standard prompt for all non-first sessions

---

## [1.2.0] - 2026-04-13

### Added

- `docs/branch-protection-rules.md` — protection settings for `main` AND `develop` branches
- `docs/merge-request-workflow.md` — full merge order with 10-step (feature→develop) and 12-step (develop→main) verification flows
- `docs/cicd-variables.md` — complete GitLab CI/CD variable reference with masked/protected flags
- Hotfix workflow documentation (main → hotfix/* → main + develop)
- `no-commit-to-branch` pre-commit hook blocking direct commits to `main` and `develop`

### Changed

- Completely rewritten prompt 16 with enterprise-grade CI/CD pipeline design
  - 5 clear stages: validate, security, plan, deploy, notify
  - All deploy jobs are `when: manual` (no auto-apply, even for dev)
  - Proper `rules:` syntax (no `only:`/`except:`)
  - Inline comments explaining WHY each job exists
  - SARIF artifact output for security scans
  - Readable plan text artifacts for MR review
- `develop` branch now protected (same as `main`: no direct push, MR required, pipeline must pass)
- MASTER-EXECUTION.md Phase 4 expanded from 2 steps to 5 steps covering branch protection, merge workflow, and CI/CD variables
- CLAUDE.md git workflow updated with develop protection, strict merge order, and hotfix branch type
- Trello board setup now includes mandatory cleanup step (archive template-generated content before creating project cards)
- `.trello/config.json` updated with `board_cleanup` configuration section
- Prompt 18 updated with board cleanup as Step 2

### Fixed

- Pipeline rules matrix now correctly scopes rec validation to develop/main only (not feature branches)
- prd validation and planning now correctly scoped to main-related events only

---

## [1.1.0] - 2026-04-13

### Added

- `.ops/` folder for project progress tracking and session continuity
  - `progress-tracker.md` — global progress, phase status, session log
  - `interruption-recovery.md` — next actions after session interruption
  - `STATUS.md` — per-module status dashboard
- `.trello/` folder for Trello board automation and integration
  - `config.json` — board structure, list definitions, label conventions
  - `TRELLO-SYNC.md` — full synchronization protocol
- Prompt 17: Project tracking and `.ops/` management
- Prompt 18: Trello automated project management and synchronization
- Updated MASTER-EXECUTION.md with Phase 7 (Project Tracking) and Phase 8 (Trello Sync)
- Git author configured as Armand_isds2021 / kouassiarmand.amoussou@gmail.com across all files

### Changed

- Updated authorship in CLAUDE.md, README.md, SKILL.md, git-workflow.md to include GitLab username and email
- Updated 00-index.md with prompts 17 and 18

---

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
