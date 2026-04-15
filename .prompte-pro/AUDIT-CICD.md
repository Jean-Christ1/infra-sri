# AUDIT CI/CD — Pipeline Analysis, Debug, and Verification

## PURPOSE

Perform a complete analysis of the CI/CD pipeline, pre-commit hooks, branch protections, and merge workflow. Verify that everything functions correctly, detect configuration errors, test edge cases, and ensure the pipeline would actually work on a real GitLab instance.

---

## PHASE P0 — LOAD AND PARSE

1. Read `.gitlab-ci.yml` completely — parse every stage, job, rule, artifact, and variable.
2. Read `.pre-commit-config.yaml` completely — parse every repo, hook, and argument.
3. Read `docs/branch-protection-rules.md` — understand expected protections.
4. Read `docs/merge-request-workflow.md` — understand expected merge flow.
5. Read `docs/cicd-variables.md` — understand required CI/CD variables.
6. Read `.gitlab/merge_request_templates/default.md` — verify template completeness.

---

## PHASE P1 — YAML VALIDATION

```bash
python3 -c "
import yaml, sys
try:
    with open('.gitlab-ci.yml') as f:
        data = yaml.safe_load(f)
    print('VALID YAML')
    print(f'Stages: {data.get(\"stages\", [])}')
    jobs = [k for k in data.keys() if not k.startswith('.') and k not in ('stages', 'variables', 'default', 'cache', 'workflow')]
    print(f'Jobs: {jobs}')
except Exception as e:
    print(f'INVALID: {e}')
    sys.exit(1)
"
```

```bash
python3 -c "
import yaml, sys
try:
    with open('.pre-commit-config.yaml') as f:
        data = yaml.safe_load(f)
    print('VALID YAML')
    for repo in data.get('repos', []):
        for hook in repo.get('hooks', []):
            print(f'  Hook: {hook[\"id\"]}')
except Exception as e:
    print(f'INVALID: {e}')
    sys.exit(1)
"
```

---

## PHASE P2 — JOB-BY-JOB ANALYSIS

For each job in `.gitlab-ci.yml`, verify:

| Check | Expected |
|-------|----------|
| Stage assignment | Job belongs to correct stage |
| Image | Image exists and is correct for the task |
| Script | Commands are syntactically correct |
| Rules | Triggers match the pipeline rules matrix |
| Dependencies | `dependencies:` or `needs:` reference existing jobs |
| Artifacts | Paths are correct, expiration is set |
| Variables | Job uses only defined variables |
| Allow failure | Only `allow_failure: true` on non-critical jobs (tfsec, notify) |
| Environment | Only deploy jobs reference environments |
| When | Deploy jobs have `when: manual` |

---

## PHASE P3 — RULES MATRIX SIMULATION

Simulate each trigger scenario and list which jobs would run:

### Scenario 1: Push to `feature/networking`
Expected: terraform-fmt, terraform-validate-dev, secrets-scan
NOT expected: plan-rec, plan-prd, any deploy job

### Scenario 2: MR from `feature/networking` to `develop`
Expected: terraform-fmt, terraform-validate-dev, terraform-validate-rec, secrets-scan, tfsec-scan, terraform-plan-dev, terraform-plan-rec
NOT expected: plan-prd, any deploy job

### Scenario 3: Push to `develop` (after merge)
Expected: terraform-fmt, terraform-validate-dev, terraform-validate-rec, secrets-scan, tfsec-scan, terraform-plan-dev, terraform-plan-rec, terraform-apply-dev (manual), terraform-apply-rec (manual), deployment-status
NOT expected: plan-prd, apply-prd

### Scenario 4: MR from `develop` to `main`
Expected: all validate, all security, all plan jobs
NOT expected: any deploy job

### Scenario 5: Push to `main` (after merge)
Expected: all validate, all security, all plan jobs, terraform-apply-prd (manual), deployment-status
NOT expected: apply-dev, apply-rec (those run from develop)

For each scenario, trace through the `rules:` conditions and verify the outcome.

---

## PHASE P4 — SECURITY ANALYSIS

1. Grep `.gitlab-ci.yml` for any hardcoded credentials, tokens, or passwords.
2. Verify all sensitive values reference `$CI_*` or custom `$VARIABLE` names.
3. Check that `GCP_SA_KEY` is marked as masked and protected in docs.
4. Verify gitleaks job is `allow_failure: false` (hard gate).
5. Verify no job uses `--force` or dangerous flags.

---

## PHASE P5 — EDGE CASE ANALYSIS

1. What happens if `terraform init` fails (network issue, wrong credentials)?
2. What happens if a plan job fails — does the deploy job still appear as triggerable?
3. What happens if someone creates a branch called `main-backup` — do rules accidentally match?
4. What happens if someone tags a commit — do unexpected jobs run?
5. What happens if the cache is stale — do jobs fail silently?

---

## PHASE P6 — REPORT

```
═══ RAPPORT AUDIT CI/CD — INFRA-SRI ═══

YAML Validation     : [VALID / INVALID]
Jobs Found          : [N]
Stages              : [list]

SIMULATION DES SCÉNARIOS:
  Feature push       : [CORRECT / ERREUR — detail]
  MR → develop       : [CORRECT / ERREUR — detail]
  Push develop       : [CORRECT / ERREUR — detail]
  MR → main          : [CORRECT / ERREUR — detail]
  Push main          : [CORRECT / ERREUR — detail]

ERREURS DETECTEES:
  1. [job] — [problem]
  ...

SECURITE:
  Credentials in YAML  : [CLEAN / EXPOSED]
  Gitleaks hard gate   : [YES / NO]
  Protected variables  : [DOCUMENTED / MISSING]

EDGE CASES:
  1. [scenario] — [impact]
  ...

VERDICT: [OPERATIONNEL / A CORRIGER / CRITIQUE]

═══ FIN ═══
```

---

## EXECUTION RULES

1. **Parse, don't assume.** Read the actual YAML. Don't assume jobs exist because they should.
2. **Simulate honestly.** Trace the rules conditions for each scenario step by step.
3. **Test the negative.** Verify that jobs do NOT run when they shouldn't, not just that they run when they should.
