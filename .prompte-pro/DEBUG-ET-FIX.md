# DEBUG ET FIX — Find and Fix All Errors

## PURPOSE

Systematically find every error, bug, validation failure, misconfiguration, and inconsistency in the project. Fix each one. Verify the fix works. Commit. This prompt is aggressive — it hunts for problems that would cause real failures in production.

---

## PHASE D0 — LOAD CONTEXT

1. Read `CLAUDE.md` for rules and conventions.
2. Read `.ops/progress-tracker.md` for current state.
3. Read the requirements specification document.

---

## PHASE D1 — TERRAFORM VALIDATION SWEEP

### Step D1.1 — Format Check

```bash
terraform fmt -check -recursive -diff
```

If ANY file fails: fix it with `terraform fmt -recursive`, then commit: `"Fix terraform formatting"`.

### Step D1.2 — Validate Every Environment

For each environment (dev, rec, prd):

```bash
cd environments/<env>
terraform init -backend=false
terraform validate
```

If ANY environment fails:
1. Read the FULL error message.
2. Trace the error to the exact file and line.
3. Identify the root cause (missing variable, wrong type, broken reference, missing provider, syntax error).
4. Fix the root cause (not the symptom).
5. Re-validate to confirm the fix.
6. Check if the same error pattern exists in other environments.
7. Commit: `"Fix [specific error] in [module/environment]"`.

### Step D1.3 — Plan Dry Run (if possible)

```bash
cd environments/dev
terraform init -backend=false
terraform plan -input=false 2>&1 | head -100
```

Even without a real backend, this catches:
- Missing required variables.
- Type mismatches.
- Invalid resource configurations.
- Circular dependencies.

---

## PHASE D2 — CODE CONSISTENCY CHECK

### Step D2.1 — Module Interface Consistency

For each module, verify:
- Every variable declared in `variables.tf` is actually USED in `main.tf`.
- Every variable USED in `main.tf` is actually DECLARED in `variables.tf`.
- Every output declared in `outputs.tf` references a real resource or data source.
- `versions.tf` has the correct provider constraints.

### Step D2.2 — Environment Wiring Consistency

For each environment, verify:
- Every module call in `main.tf` passes ALL required variables.
- No module call passes variables that don't exist.
- Module source paths are correct (`../../modules/<name>`).
- `depends_on` references are valid where used.
- Variable values in `terraform.tfvars` match the types declared in `variables.tf`.

### Step D2.3 — Cross-Environment Consistency

Verify:
- All 3 environments call the SAME set of modules (same sources).
- Only variable VALUES differ between environments (not structure).
- Production has stricter settings than dev (more replicas, bigger instances, tighter security).

Fix any inconsistency found.

---

## PHASE D3 — SECURITY BUG HUNT

### Step D3.1 — Secrets in Code

```bash
grep -rn "password\|secret\|api_key\|token\|credential\|private_key" --include="*.tf" --include="*.tfvars" --include="*.yml" --include="*.yaml" --include="*.json" .
```

For each match: determine if it's a variable declaration (safe) or an actual value (BUG). Fix any real credential.

### Step D3.2 — IAM Over-Privilege

Search all IAM bindings:
```bash
grep -rn "roles/" modules/iam/
```

Flag and fix:
- `roles/owner` — NEVER acceptable. Replace with specific roles.
- `roles/editor` — almost never acceptable. Replace with specific roles.
- Any role broader than needed.

### Step D3.3 — Network Exposure

Check `modules/networking/` for:
- Firewall rules with `0.0.0.0/0` source — should be restricted.
- Public IP enabled on any resource that should be private.
- Missing VPC connector for Cloud Run.

### Step D3.4 — Encryption and Protection

Check:
- Cloud SQL: `deletion_protection = true`, encryption enabled, private IP.
- GCS: uniform bucket-level access, encryption.
- Artifact Registry: cleanup policy, no public access.

---

## PHASE D4 — DOCUMENTATION BUG HUNT

1. Every module `README.md`: does the variables table match ACTUAL variables in `variables.tf`?
2. Every module `README.md`: does the outputs table match ACTUAL outputs in `outputs.tf`?
3. `README.md` at root: does the module catalog match what actually exists?
4. `CHANGELOG.md`: does the latest entry describe the actual current state?
5. `docs/git-workflow.md`: does it match the actual branch structure?

Fix any drift between docs and reality.

---

## PHASE D5 — CI/CD PIPELINE VALIDATION

### Step D5.1 — YAML Syntax

```bash
python3 -c "import yaml; yaml.safe_load(open('.gitlab-ci.yml'))" 2>&1
```

### Step D5.2 — Pipeline Logic Review

Read `.gitlab-ci.yml` and check:
- Every job has explicit `rules:` (no `only:`/`except:`).
- All deploy jobs have `when: manual`.
- Deploy-prd only runs from `main` branch.
- Deploy-dev/rec only runs from `develop` branch.
- Security scan jobs exist and are not `allow_failure: true` for gitleaks.
- Plan artifacts are stored for MR review.
- No credentials in the YAML.

### Step D5.3 — Pre-Commit Config

```bash
python3 -c "import yaml; yaml.safe_load(open('.pre-commit-config.yaml'))" 2>&1
```

Check hooks are correctly configured.

---

## PHASE D6 — GIT INTEGRITY CHECK

```bash
git fsck
git log --oneline --all | wc -l
git branch --merged develop
git branch --no-merged develop
```

Check:
- No corrupted objects.
- Feature branches that should be merged are merged.
- No orphan branches.
- Commit messages follow conventions.

---

## PHASE D7 — FIX REPORT

Output a fix report in French:

```
═══ RAPPORT DE DEBOGAGE ═══

Erreurs corrigées    : [N]
Avertissements       : [N]
Fichiers modifiés    : [list]
Commits créés        : [list with messages]

CORRECTIONS APPLIQUEES:
1. [file] — [what was wrong] — [what was fixed]
2. ...

PROBLEMES RESTANTS (non corrigibles automatiquement):
1. [problem] — [why manual intervention needed]

ÉTAT APRÈS CORRECTION:
  terraform fmt   : PASS
  validate dev    : PASS / FAIL
  validate rec    : PASS / FAIL
  validate prd    : PASS / FAIL
  secrets scan    : CLEAN
  pipeline YAML   : VALID

═══ FIN DU RAPPORT ═══
```

---

## PHASE D8 — UPDATE TRACKING

1. Update `.ops/` files with corrections applied.
2. Commit: `"Update project tracking after debug session"`

---

## EXECUTION RULES

1. **Fix the root cause, not the symptom.** If a variable is missing in 3 environments, fix the module, not each environment separately.
2. **Zero hallucination.** If terraform validate fails and you cannot determine why, say so. Do not pretend it passes.
3. **Zero hidden bugs.** Do not skip a check because you assume it's fine. Run the command. Read the output.
4. **Commit after each fix.** Small atomic commits, not one big commit at the end.
5. **Explain every fix in French.** The user must understand what was wrong and why the fix is correct.
