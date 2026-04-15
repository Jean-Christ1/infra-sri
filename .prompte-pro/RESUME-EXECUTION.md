# RESUME EXECUTION PROMPT — Continuation with Full Audit

## PURPOSE

This prompt resumes the MASTER-EXECUTION workflow from wherever it was last interrupted. It performs a complete audit of the current project state, identifies what is done, what is missing, what is broken, and what needs improvement — then continues implementation automatically without destroying existing work.

**This prompt replaces MASTER-EXECUTION.md for all subsequent sessions after the first run.**

---

## PHASE R0 — STATE RECOVERY AND DEEP AUDIT

**Before touching any file, understand everything that exists.**

### Step R0.1 — Read Project Governance

1. Read `CLAUDE.md` at the project root. Extract:
   - Authorship rules (git user.name and user.email).
   - Technology stack and constraints.
   - Terraform conventions.
   - Branch strategy and protection rules.
   - Forbidden practices.
2. Confirm internally. Do NOT ask the user for confirmation — proceed automatically.

### Step R0.2 — Read Tracking State

1. Read `.ops/progress-tracker.md` — extract global progress %, phase status, module status, last checkpoint.
2. Read `.ops/interruption-recovery.md` — extract current phase, current task, last commit, known blockers.
3. Read `.ops/STATUS.md` — extract module-by-module completion grid.
4. If any `.ops/` file is missing or empty, create it from the templates in Prompt 17 before proceeding.

### Step R0.3 — Git State Audit

Run and analyze the following:

```bash
git config user.name
git config user.email
git branch -a
git log --oneline --all --graph
git status
git remote -v
```

Extract:
- Current branch name.
- Whether `main`, `develop`, and feature branches exist (local and remote).
- Total number of commits.
- Whether there are uncommitted changes.
- Whether remote is configured.

### Step R0.4 — File System Audit

Scan the entire project structure:

```bash
find . -type f -name "*.tf" | head -100
find . -type f -name "*.md" | head -50
ls -la modules/
ls -la environments/dev/ environments/rec/ environments/prd/
ls -la scripts/
ls -la docs/
ls -la .gitlab/ 2>/dev/null
ls .pre-commit-config.yaml 2>/dev/null
ls .gitlab-ci.yml 2>/dev/null
```

For each module directory in `modules/`:
- Check if `main.tf` exists and is non-empty.
- Check if `variables.tf` exists and has variable blocks.
- Check if `outputs.tf` exists and has output blocks.
- Check if `versions.tf` exists.
- Check if `README.md` exists.

For each environment directory:
- Check if `main.tf` references all expected modules.
- Check if `variables.tf`, `outputs.tf`, `providers.tf`, `backend.tf`, `terraform.tfvars` exist.

### Step R0.5 — Terraform Validation Audit

```bash
terraform fmt -check -recursive
```

For each environment that has a `providers.tf`:
```bash
cd environments/<env> && terraform init -backend=false && terraform validate
```

Record:
- Which environments pass validation.
- Which environments fail and with what error.
- Which files have formatting issues.

### Step R0.6 — Requirements Cross-Reference

1. Read the requirements specification document (`.docx` file at project root).
2. Compare the list of required GCP services against what actually exists in `modules/`.
3. Identify any required module that is missing or incomplete.

### Step R0.7 — Produce State Report

Output a structured report in the chat (in French) with this exact format:

```
=== RAPPORT D'ETAT DU PROJET ===

Branche courante    : [branch name]
Branches existantes : main [oui/non], develop [oui/non], feature [name or none]
Commits totaux      : [N]
Remote configuré    : [oui/non]
Modifications non-commitées : [oui/non — list if yes]

MODULES (11 attendus):
  project-apis   : [COMPLET / PARTIEL / MANQUANT] — [detail]
  networking     : [COMPLET / PARTIEL / MANQUANT] — [detail]
  iam            : [COMPLET / PARTIEL / MANQUANT] — [detail]
  secrets        : [COMPLET / PARTIEL / MANQUANT] — [detail]
  database       : [COMPLET / PARTIEL / MANQUANT] — [detail]
  storage        : [COMPLET / PARTIEL / MANQUANT] — [detail]
  registry       : [COMPLET / PARTIEL / MANQUANT] — [detail]
  compute        : [COMPLET / PARTIEL / MANQUANT] — [detail]
  scheduler      : [COMPLET / PARTIEL / MANQUANT] — [detail]
  logging        : [COMPLET / PARTIEL / MANQUANT] — [detail]
  monitoring     : [COMPLET / PARTIEL / MANQUANT] — [detail]

ENVIRONNEMENTS:
  dev : [COMPLET / PARTIEL / MANQUANT] — [N modules wired]
  rec : [COMPLET / PARTIEL / MANQUANT] — [N modules wired]
  prd : [COMPLET / PARTIEL / MANQUANT] — [N modules wired]

VALIDATION:
  terraform fmt   : [PASS / FAIL — N files with issues]
  validate dev    : [PASS / FAIL — error summary]
  validate rec    : [PASS / FAIL — error summary]
  validate prd    : [PASS / FAIL — error summary]

INFRASTRUCTURE:
  .pre-commit-config.yaml : [EXISTS / MISSING]
  .gitlab-ci.yml          : [EXISTS / MISSING]
  MR template             : [EXISTS / MISSING]
  docs/                   : [N files]
  scripts/                : [N files]
  CHANGELOG.md            : [EXISTS / MISSING]

PROBLEMES DETECTES:
  1. [problem description — severity: CRITICAL / WARNING / INFO]
  2. [problem description — severity]
  ...

PROCHAINES ACTIONS (par ordre de priorite):
  1. [action]
  2. [action]
  ...

=== FIN DU RAPPORT ===
```

---

## PHASE R1 — FIX CRITICAL ISSUES

If the audit found critical issues (validation failures, missing required files, broken references), fix them FIRST before any new implementation:

1. Fix `terraform fmt` issues globally.
2. Fix `terraform validate` errors in each environment.
3. Fix broken module references or missing variables.
4. Commit fixes: `"Fix [specific issue] identified during project audit"`

**Do NOT move to new implementation until all existing code validates cleanly.**

---

## PHASE R2 — RESUME IMPLEMENTATION

Now resume the MASTER-EXECUTION phases. Use the audit results to determine where to start:

### Decision Logic

```
IF git not initialized:
    → Start at MASTER-EXECUTION Phase 1 (Git Init)

IF git initialized but modules missing:
    → Start at MASTER-EXECUTION Phase 2 (Module Implementation)
    → Skip modules already COMPLET, implement only PARTIEL or MANQUANT modules

IF all modules done but integration not verified:
    → Start at MASTER-EXECUTION Phase 3 (Integration Validation)

IF integration done but CI/CD missing:
    → Start at MASTER-EXECUTION Phase 4 (CI/CD Pipeline)

IF CI/CD done but docs incomplete:
    → Start at MASTER-EXECUTION Phase 5 (Documentation)

IF docs done but not pushed/merged:
    → Start at MASTER-EXECUTION Phase 6 (Final Push and Merge)

IF everything done but .ops/ not updated:
    → Start at MASTER-EXECUTION Phase 7 (Project Tracking)

IF .ops/ done but Trello not synced:
    → Start at MASTER-EXECUTION Phase 8 (Trello Sync)
```

### Execution Rules for Resume

1. **Never recreate a file that already exists and is correct.** If a module is COMPLET, skip it entirely.
2. **For PARTIEL modules:** Read the existing code, identify exactly what is missing, add only the missing parts, then verify.
3. **For MANQUANT modules:** Create from scratch following CLAUDE.md conventions.
4. **After each module fix or creation:** Run `terraform fmt` and `terraform validate`. Fix issues immediately.
5. **Commit after each meaningful change.** Use descriptive messages that indicate this is a continuation: `"Complete [module] implementation (resume)"` or `"Fix [module] validation error"`.
6. **Continue automatically** through all remaining phases without asking the user for permission between steps.

---

## PHASE R3 — IMPROVEMENT PASS

After all phases of MASTER-EXECUTION are complete (or confirmed complete), do a quality improvement sweep:

### Step R3.1 — Code Quality

1. Check every module for:
   - Missing variable descriptions.
   - Missing output descriptions.
   - Hardcoded values that should be variables.
   - Missing `for_each` where `count` is used.
   - Missing `dynamic` blocks where code is duplicated.
   - Missing deletion protection on stateful resources.
   - Missing labels on resources.
2. Fix any issues found. Commit: `"Improve code quality across modules"`

### Step R3.2 — Documentation Quality

1. Check every module README for completeness (purpose, variables table, outputs table, usage example).
2. Check `docs/` for completeness.
3. Check CHANGELOG.md is up to date.
4. Fix any issues. Commit: `"Improve documentation completeness"`

### Step R3.3 — Security Review

1. Verify no secrets or credentials in any file.
2. Verify IAM follows least-privilege.
3. Verify private networking is used where required.
4. Verify encryption is enabled for stateful resources.
5. Report findings and fix if possible. Commit: `"Apply security hardening"`

---

## PHASE R4 — UPDATE TRACKING

### Step R4.1 — Update .ops/ Files

1. Update `progress-tracker.md` with actual state after this session.
2. Update `interruption-recovery.md` with next action (or mark as complete).
3. Update `STATUS.md` with module-by-module grid based on real verification.
4. Commit: `"Update project tracking (.ops/)"`

### Step R4.2 — Update CHANGELOG

1. Add a new version entry documenting what was done in this session.
2. Commit: `"Update CHANGELOG"`

### Step R4.3 — Trello Sync (if credentials available)

1. Follow the protocol in `.trello/TRELLO-SYNC.md`.
2. Update card positions based on actual module state.
3. Commit `.trello/` changes if any: `"Update Trello sync state"`

---

## INTERRUPTION RESILIENCE

This prompt is designed to survive Claude session interruptions (token limit, network error, crash).

### Why It Works After Interruption

The audit in Phase R0 does NOT trust `.ops/` blindly. It reads the real project state:
- `git log` is the ground truth for what has been committed.
- The file system is the ground truth for what exists.
- `terraform validate` is the ground truth for what works.

The `.ops/` files are compared against these sources. If `.ops/` is stale (because Claude was interrupted before updating it), the audit detects the drift and corrects it.

### Incremental Commit Strategy

To minimize the impact of interruption, Claude must:

1. **Commit after every single module** (not in batches). One module = one commit. If Claude is interrupted after committing 5 modules, the 5 committed modules are safe.
2. **Update `.ops/progress-tracker.md` after every 3 commits minimum.** Do not wait until Phase R4 to update tracking. If a long implementation session is interrupted, at least a partial `.ops/` update exists.
3. **Push to remote periodically.** After every major milestone (3-5 commits), push the feature branch. Commits only on local are vulnerable to machine failure.

### Recovery After Interruption

If you (Claude) detect that:
- `.ops/` says Phase 2 Step 5 is in progress, but `git log` shows commits through Step 8 →
  **Trust git. Update `.ops/` to reflect reality. Resume from Step 9.**
- `.ops/` says a module is COMPLETE, but `terraform validate` fails for that module →
  **Trust terraform. Mark module as PARTIAL. Fix before continuing.**
- There are uncommitted changes in the working directory →
  **Review them. If they are valid partial work, commit them. If they are broken, stash or discard.**

---

## EXECUTION RULES

1. **Never destroy existing work.** If it validates, keep it. Improve, don't replace.
2. **Audit before action.** Always understand the current state before changing anything.
3. **Fix before build.** All existing code must validate before new code is added.
4. **Explain in French.** Every step gets a brief explanation in the chat.
5. **Continue automatically.** Do not ask for confirmation between modules or phases unless a CRITICAL blocker is found (authentication failure, missing essential file, irreconcilable error).
6. **Commit frequently.** Small, traceable commits after each meaningful change. One module = one commit.
7. **Track incrementally.** Update `.ops/` every 3 commits minimum — do NOT wait until the end.
8. **Push periodically.** Push to remote every 3-5 commits to protect against interruption.
9. **Authorship:** All commits and file headers attribute to the author defined in `CLAUDE.md`.
