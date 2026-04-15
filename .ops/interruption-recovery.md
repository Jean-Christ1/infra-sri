# INFRA-SRI — INTERRUPTION RECOVERY

Author: Armand Amoussou (Armand_isds2021)
Last Update: 2026-04-13 00:00 UTC

---

## PURPOSE

This file ensures continuity between sessions. Any session (Claude Code, Claude Desktop, or manual) must read this file FIRST to resume work without loss or duplication.

---

## CURRENT STATE

| Field | Value |
|-------|-------|
| Current phase | Phase 0 — Not started |
| Current task | Execute MASTER-EXECUTION.md |
| Blocked by | Nothing — ready to start |
| Branch | (not yet created) |
| Last commit | (none) |

---

## NEXT SESSION MUST

1. Read `CLAUDE.md` completely.
2. Read `.ops/progress-tracker.md` for current state.
3. Read `.ops/STATUS.md` for module-by-module status.
4. Resume from the exact point indicated above.
5. Never restart from scratch.
6. Never recreate files already marked as complete.

---

## PENDING VALIDATIONS

(none at this time)

---

## KNOWN BLOCKERS

| Blocker | Impact | Resolution |
|---------|--------|------------|
| GCP project ID not confirmed | Cannot run `terraform plan` | Awaiting client decision |
| Naming convention not finalized | Module resource names TBD | Awaiting client decision |
| Remote git origin not configured | Cannot push branches | Configure GitLab remote URL |

---

## RECOVERY PROTOCOL

```
STEP 1: Read CLAUDE.md
STEP 2: Read .ops/progress-tracker.md
STEP 3: Read .ops/interruption-recovery.md (this file)
STEP 4: Read .ops/STATUS.md
STEP 5: Run `git status` and `git log --oneline -10`
STEP 6: Compare git state with progress-tracker
STEP 7: Resume from the exact next task
STEP 8: After work, update ALL .ops/ files before ending session
```
