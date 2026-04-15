# AUDIT COMPLET — Full Project Audit with Detailed Progress Report

## PURPOSE

Perform an exhaustive, detailed, zero-tolerance audit of the entire project. Produce a professional audit report with per-module progress percentages, global completion rate, and a prioritized action plan. This prompt is purely diagnostic — it does NOT modify any file unless explicitly fixing a critical validation error.

---

## PHASE A0 — LOAD CONTEXT

1. Read `CLAUDE.md` — extract all rules, conventions, and requirements.
2. Read `.ops/progress-tracker.md`, `.ops/interruption-recovery.md`, `.ops/STATUS.md`.
3. Read the requirements specification document (`.docx` at project root).
4. Read `.trello/config.json` for module list.

---

## PHASE A1 — GIT AUDIT

```bash
git config user.name && git config user.email
git branch -a
git log --oneline --all --graph
git status
git remote -v
git log --format="%H %s" --all
```

Verify:
- Author config matches CLAUDE.md (Armand_isds2021 / kouassiarmand.amoussou@gmail.com).
- Branch structure: main (exists + protected), develop (exists + protected), feature branches.
- No uncommitted changes lingering.
- Remote configured and reachable.
- Commit messages follow conventions (English, imperative mood).

---

## PHASE A2 — MODULE-BY-MODULE DEEP AUDIT

For EACH of the 11 expected modules, perform a complete inspection:

### Per-Module Checklist (score each item 0 or 1)

| # | Check | Weight |
|---|-------|--------|
| 1 | `main.tf` exists and is non-empty | 10% |
| 2 | `main.tf` uses `for_each` (never `count`) | 5% |
| 3 | `main.tf` uses variables (no hardcoded values) | 10% |
| 4 | `variables.tf` exists with all variables having `description` and `type` | 10% |
| 5 | `variables.tf` has `validation` blocks for critical inputs | 5% |
| 6 | `outputs.tf` exists with all outputs having `description` | 5% |
| 7 | `versions.tf` exists with provider constraints | 5% |
| 8 | `README.md` exists with purpose, variables table, outputs table, usage example | 10% |
| 9 | Module wired in `environments/dev/main.tf` | 10% |
| 10 | Module wired in `environments/rec/main.tf` | 5% |
| 11 | Module wired in `environments/prd/main.tf` | 5% |
| 12 | `terraform validate` passes with this module | 10% |
| 13 | Labels applied to all resources | 5% |
| 14 | Deletion protection on stateful resources (if applicable) | 5% |

**Module score** = sum of passed checks × weight = X%

### Module Classification

| Score | Classification |
|-------|---------------|
| 100% | COMPLET — production-ready |
| 80-99% | QUASI-COMPLET — minor gaps |
| 50-79% | PARTIEL — significant work remaining |
| 20-49% | EBAUCHE — started but far from complete |
| 1-19% | MINIMAL — barely started |
| 0% | MANQUANT — does not exist |

---

## PHASE A3 — ENVIRONMENT AUDIT

For EACH environment (dev, rec, prd):

| Check | Pass/Fail |
|-------|-----------|
| `main.tf` exists and references all modules | |
| `variables.tf` exists with all required variables | |
| `outputs.tf` exists | |
| `providers.tf` exists with correct provider config | |
| `backend.tf` exists with remote state config | |
| `terraform.tfvars` exists with environment-specific values | |
| `versions.tf` exists | |
| `terraform init -backend=false` succeeds | |
| `terraform validate` succeeds | |
| `terraform fmt -check` passes | |
| Module call count matches expected (11 modules) | |

**Environment score** = passed checks / total checks × 100%

---

## PHASE A4 — CI/CD AND DEVOPS AUDIT

| Check | Pass/Fail | Notes |
|-------|-----------|-------|
| `.pre-commit-config.yaml` exists | | |
| Has terraform fmt hook | | |
| Has terraform validate hook | | |
| Has gitleaks hook | | |
| Has no-commit-to-branch (main + develop) | | |
| `.gitlab-ci.yml` exists | | |
| Has 5 stages (validate, security, plan, deploy, notify) | | |
| All deploy jobs are `when: manual` | | |
| Uses `rules:` syntax (not `only:`/`except:`) | | |
| No credentials in YAML | | |
| Plan artifacts stored for review | | |
| `.gitlab/merge_request_templates/default.md` exists | | |
| `docs/branch-protection-rules.md` exists | | |
| `docs/merge-request-workflow.md` exists | | |
| `docs/cicd-variables.md` exists | | |

---

## PHASE A5 — DOCUMENTATION AUDIT

| Check | Pass/Fail |
|-------|-----------|
| `README.md` complete (overview, modules, structure, prerequisites) | |
| `CLAUDE.md` up to date | |
| `CHANGELOG.md` up to date | |
| `docs/architecture-overview.md` exists | |
| `docs/provisioning-runbook.md` exists | |
| `docs/troubleshooting-guide.md` exists | |
| `docs/git-workflow.md` exists and complete | |
| Every module has a `README.md` | |
| All file headers have correct authorship | |

---

## PHASE A6 — SECURITY AUDIT

| Check | Pass/Fail |
|-------|-----------|
| No secrets/credentials in any committed file | |
| No `.env` files committed | |
| `.gitignore` excludes sensitive files | |
| IAM follows least-privilege (no `roles/owner`, no `roles/editor`) | |
| Database uses private IP only | |
| Encryption enabled for Cloud SQL | |
| Encryption enabled for GCS buckets | |
| VPC connector used for Cloud Run | |
| Secret Manager for all sensitive values | |
| Deletion protection on stateful resources | |

---

## PHASE A7 — REQUIREMENTS CROSS-REFERENCE

Read the CDC (requirements document) and verify:

| Requirement | Implemented | Module | Status |
|-------------|-------------|--------|--------|
| [Each service listed in CDC] | Yes/No | [module] | [detail] |

Identify:
- Requirements implemented but not in CDC (scope creep).
- Requirements in CDC but not implemented (gaps).
- Requirements partially implemented (partial coverage).

---

## PHASE A8 — PRODUCE AUDIT REPORT

Output the complete report in the chat in French:

```
╔══════════════════════════════════════════════════════════╗
║          RAPPORT D'AUDIT COMPLET — INFRA-SRI            ║
║          Date: [YYYY-MM-DD HH:MM UTC]                   ║
║          Auditeur: Claude (assisté par Armand_isds2021)  ║
╚══════════════════════════════════════════════════════════╝

═══ PROGRESSION GLOBALE ═══

  ████████████░░░░░░░░  58%    (exemple)

═══ SCORES PAR MODULE ═══

  project-apis   ████████████████████ 100%  COMPLET
  networking     ████████████████░░░░  80%  QUASI-COMPLET — README manquant
  iam            ████████████░░░░░░░░  60%  PARTIEL — pas wired dans rec/prd
  secrets        ░░░░░░░░░░░░░░░░░░░░   0%  MANQUANT
  ...

═══ SCORES PAR ENVIRONNEMENT ═══

  dev : ████████████████░░░░  80%
  rec : ████████░░░░░░░░░░░░  40%
  prd : ████████░░░░░░░░░░░░  40%

═══ SCORE CI/CD ═══

  Pipeline       : ████████████████████  100%  (ou MANQUANT)
  Pre-commit     : ████████████████████  100%  (ou MANQUANT)
  Branch protect : ████████████████████  100%  (ou MANQUANT)
  MR workflow    : ████████████████████  100%  (ou MANQUANT)

═══ SCORE DOCUMENTATION ═══  XX%
═══ SCORE SECURITE ═══  XX%
═══ COUVERTURE CDC ═══  XX%

═══ PROBLEMES CRITIQUES (à corriger immédiatement) ═══

  1. [CRITIQUE] [description]
  2. [CRITIQUE] [description]

═══ AVERTISSEMENTS (à planifier) ═══

  1. [WARNING] [description]
  2. [WARNING] [description]

═══ AMELIORATIONS SUGGEREES ═══

  1. [INFO] [description]

═══ TOP 10 ACTIONS PRIORITAIRES ═══

  1. [action] — impact: [HIGH/MEDIUM/LOW]
  2. [action]
  ...

═══ FIN DU RAPPORT ═══
```

---

## EXECUTION RULES

1. **Read-only by default.** This audit does NOT modify files. Exception: if `terraform fmt` or `terraform validate` reveals a trivially fixable syntax error, fix it and commit separately.
2. **Zero tolerance for hallucination.** If you cannot verify a check (e.g., cannot run terraform), mark it as UNKNOWN, not PASS.
3. **Zero bias.** Do not inflate scores to be encouraging. A module at 60% is 60%, not "almost done."
4. **Be exhaustive.** Check every file, every module, every environment. Missing a single module invalidates the audit.
5. **Explain in French.** The report and all explanations are in French.
