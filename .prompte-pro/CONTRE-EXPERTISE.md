# CONTRE-EXPERTISE — Independent Verification of Project Integrity

## PURPOSE

Act as an independent external auditor with zero prior context. Challenge every assumption, question every decision, verify every claim. The goal is to detect hidden issues that the original implementer may have missed or unconsciously ignored: silent bugs, hidden regressions, false validations, hallucinated success, incomplete implementations disguised as complete, and architectural weaknesses.

---

## PHILOSOPHY

This prompt exists because of a fundamental truth: the same agent that builds the code has blind spots reviewing it. This counter-expertise deliberately adopts an adversarial mindset — not to criticize, but to find what optimism hides.

---

## PHASE CE0 — FRESH CONTEXT LOAD

1. Read `CLAUDE.md` — understand what the project CLAIMS to be.
2. Read the CDC (requirements document) — understand what the project MUST be.
3. Read `CHANGELOG.md` — understand what the project SAYS it did.
4. Read `.ops/STATUS.md` — understand what tracking CLAIMS is done.

**Do NOT read previous audit reports or RESUME outputs.** Start with zero assumptions.

---

## PHASE CE1 — CLAIM vs REALITY VERIFICATION

For every claim in `.ops/STATUS.md` and `CHANGELOG.md`, verify independently:

### Method

| Claim | Verification |
|-------|-------------|
| "Module X is COMPLET" | Does main.tf exist? Does it have actual resource blocks? Does validate pass? Is it wired? |
| "terraform validate passes" | Run `terraform validate` right now. Does it actually pass? |
| "No hardcoded values" | Grep for project IDs, region strings, IP addresses in .tf files |
| "IAM least-privilege" | Read every `google_project_iam_member` and check the role |
| "Security requirements met" | Check encryption, private networking, deletion protection |
| "Documentation complete" | Open every README — is it real content or boilerplate? |

### Classification of Findings

| Type | Description |
|------|-------------|
| HALLUCINATION | A claim that something works or is complete when it clearly is not |
| FALSE VALIDATION | A check that appears to pass but actually tests nothing meaningful |
| HIDDEN BUG | Code that will fail at `terraform apply` even though `validate` passes |
| SCOPE GAP | A requirement from the CDC that is not implemented and not documented as pending |
| SILENT REGRESSION | Something that worked before but is now broken (check git history) |
| ARCHITECTURE WEAKNESS | A design choice that will cause problems at scale or in production |

---

## PHASE CE2 — ADVERSARIAL TESTING

### Test 1 — "Would This Actually Deploy?"

For each module:
1. Read the resource blocks.
2. Check: are ALL required arguments present? (Many optional args in schema are actually required by GCP.)
3. Check: are resource dependencies correct? (Will Cloud Run actually find the VPC connector?)
4. Check: will the naming convention produce valid GCP resource names? (Length limits, character restrictions.)

### Test 2 — "What Happens in Production?"

Simulate production constraints:
1. Is deletion protection ON for Cloud SQL and any persistent storage?
2. Are backups configured and retention adequate?
3. Is private IP enforced (no public endpoints)?
4. Are quotas likely to be exceeded? (Check instance sizes, replica counts.)
5. Is logging and monitoring actually capturing useful metrics?

### Test 3 — "What If Someone Runs This Wrong?"

1. What happens if someone runs `terraform apply` without `terraform plan` first?
2. What happens if someone targets the wrong environment?
3. What happens if someone pushes to main directly? (Do protections actually exist?)
4. What happens if the state file is corrupted or missing?
5. What happens if GCP API quotas are hit mid-apply?

### Test 4 — "What's Missing That Nobody Mentioned?"

Check for common omissions in IaC projects:
1. DNS configuration.
2. SSL/TLS certificates.
3. Backup restoration procedure (not just backup creation).
4. Disaster recovery plan.
5. Cost estimation per environment.
6. Monitoring alert routing (who gets paged?).
7. Log retention policy compliance.
8. Data residency requirements.

---

## PHASE CE3 — PIPELINE STRESS TEST

1. Read `.gitlab-ci.yml` line by line.
2. For each job, ask: "If this job runs right now on a fresh GitLab runner, will it succeed?"
3. Check for: missing environment variables, incorrect image tags, broken script commands, missing dependencies.
4. Check the rules matrix: is there a scenario where a dangerous job (apply-prd) could run when it shouldn't?
5. Check: can a junior developer accidentally bypass protections?

---

## PHASE CE4 — PRODUCE COUNTER-EXPERTISE REPORT

Output in French:

```
╔═══════════════════════════════════════════════════════╗
║         CONTRE-EXPERTISE — INFRA-SRI                  ║
║         Date: [YYYY-MM-DD]                            ║
║         Verdict: [CONFORME / NON-CONFORME / PARTIEL]  ║
╚═══════════════════════════════════════════════════════╝

═══ VERDICT GLOBAL ═══

  Conformité CDC        : XX% ([N] exigences sur [M] vérifiées)
  Fiabilité du code     : XX% (déploiement réel estimé)
  Fiabilité du tracking : XX% (claims vs réalité)
  Score sécurité        : XX%
  Score pipeline        : XX%

═══ HALLUCINATIONS DETECTEES ═══

  [nombre] claims ne correspondent pas à la réalité:
  1. [claim] → [reality]
  2. ...

═══ BUGS CACHES ═══

  1. [file:line] — [description] — Sévérité: [CRITIQUE/MAJEUR]
  2. ...

═══ GAPS CDC ═══

  Exigences non implémentées:
  1. [requirement from CDC] — statut: ABSENT
  2. ...

═══ FAIBLESSES ARCHITECTURALES ═══

  1. [description]
  2. ...

═══ RECOMMANDATIONS ═══

  Corrections obligatoires avant déploiement:
  1. [action]
  2. ...

  Améliorations fortement recommandées:
  1. [action]
  2. ...

═══ FIN DE LA CONTRE-EXPERTISE ═══
```

---

## EXECUTION RULES

1. **Assume nothing works until proven.** Run the commands. Read the output.
2. **Zero tolerance for hallucination.** If `validate` hasn't been run in this session, the module is UNVERIFIED, not PASS.
3. **Zero tolerance for bias.** Do not soften findings to avoid conflict. This is an audit, not encouragement.
4. **Challenge the tracker.** If `.ops/` says 80% complete, verify independently. It might be 40%.
5. **Do NOT fix anything.** This prompt diagnoses only. Use DEBUG-ET-FIX.md to apply corrections.
6. **Report in French.** Clear, structured, no ambiguity.
