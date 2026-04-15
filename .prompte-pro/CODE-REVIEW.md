# CODE REVIEW — Expert Review of All Terraform Code

## PURPOSE

Perform a professional code review of the entire Terraform codebase as if you were a Senior Infrastructure Engineer reviewing before production deployment. Evaluate code quality, security, maintainability, performance, and adherence to best practices. Produce a detailed review report with severity-rated findings.

---

## PHASE CR0 — LOAD CONTEXT

1. Read `CLAUDE.md` for all conventions and constraints.
2. Read the requirements specification document (CDC).
3. List all modules and environments.

---

## PHASE CR1 — MODULE-BY-MODULE REVIEW

For EACH module, review the following dimensions:

### 1. Architecture and Design (score /20)

- Is the module correctly scoped (single responsibility)?
- Are resources logically grouped?
- Is the dependency chain clear and explicit?
- Are `dynamic` blocks used where appropriate (instead of code duplication)?
- Is the module reusable across environments without modification?

### 2. Variable Design (score /15)

- All variables have `description` and `type`.
- Complex types use `object()` or `map()` correctly.
- Sensible defaults where appropriate.
- `validation` blocks for critical inputs (e.g., CIDR ranges, project IDs).
- No overly generic variable names (no `name`, `value`, `data` without context).

### 3. Resource Configuration (score /25)

- `for_each` used (never `count`).
- No hardcoded values (project IDs, regions, names).
- Labels/tags applied to all resources.
- Deletion protection on stateful resources.
- Lifecycle rules where appropriate.
- Timeouts configured for long-running operations.

### 4. Security (score /20)

- Least-privilege IAM.
- Private networking used.
- Encryption enabled.
- No secrets in code.
- Firewall rules are restrictive (no 0.0.0.0/0 unless justified).

### 5. Documentation (score /10)

- Module README with purpose, variables, outputs, usage example.
- Inline comments for non-obvious decisions.
- File headers with authorship.

### 6. Outputs (score /10)

- All useful values are exported (IDs, URLs, connection strings).
- Output descriptions are clear.
- Sensitive outputs marked as `sensitive = true`.

### Module Score

Total: /100 per module. Classification:
- 90-100: Excellent — production-ready
- 75-89: Good — minor improvements needed
- 60-74: Acceptable — several improvements required
- Below 60: Needs Rework — significant issues

---

## PHASE CR2 — ENVIRONMENT CONFIGURATION REVIEW

For each environment, review:
- Are module calls complete (all required variables passed)?
- Are values environment-appropriate (dev smaller, prd stricter)?
- Is the backend configuration correct?
- Are provider versions pinned?

---

## PHASE CR3 — CROSS-CUTTING CONCERNS REVIEW

### Naming Convention Consistency
- Are all resource names following a consistent pattern?
- Is the naming convention documented and applied everywhere?

### State Management
- Is the backend configured with locking?
- Is state encryption enabled?
- Are state file paths per-environment?

### Error Handling
- Are `precondition` / `postcondition` blocks used for critical assertions?
- Are `lifecycle` rules preventing accidental destruction?

---

## PHASE CR4 — PRODUCE REVIEW REPORT

Output in French:

```
╔═══════════════════════════════════════════════════╗
║        REVUE DE CODE — INFRA-SRI                  ║
║        Date: [YYYY-MM-DD]                         ║
║        Reviewer: Claude (pour Armand_isds2021)    ║
╚═══════════════════════════════════════════════════╝

═══ SCORE GLOBAL ═══  XX/100

═══ SCORES PAR MODULE ═══

  Module          Archi  Vars  Config  Sécu  Docs  Outputs  TOTAL
  project-apis    18/20  14/15  23/25  18/20  9/10   9/10   91/100
  networking      ...
  ...

═══ FINDINGS ═══

[CRITIQUE] module/iam — main.tf:23
  roles/editor utilisé pour le service account deploy.
  Recommandation: Remplacer par roles/cloudsql.admin + roles/run.admin.

[MAJEUR] module/database — variables.tf
  Variable `instance_tier` n'a pas de validation block.
  Recommandation: Ajouter validation pour restreindre aux tiers autorisés.

[MINEUR] module/storage — main.tf:45
  Label "managed_by" manquant sur le bucket logs-archive.
  Recommandation: Ajouter le label.

[INFO] module/compute — README.md
  Usage example utilise des valeurs hardcodées.
  Recommandation: Utiliser des variables dans l'exemple.

═══ RECOMMANDATIONS GLOBALES ═══

1. [recommendation]
2. [recommendation]

═══ FIN DE LA REVUE ═══
```

---

## EXECUTION RULES

1. **Be critical, not destructive.** Point out real issues, not style preferences.
2. **Severity levels:** CRITIQUE (security risk or will break), MAJEUR (should fix before prod), MINEUR (improvement), INFO (suggestion).
3. **Every finding must reference the exact file and line.**
4. **Do NOT auto-fix during review** unless the user asks. This is a review, not a debug session.
5. **Zero bias.** Do not give a 90/100 to be nice. Score honestly.
