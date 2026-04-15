# TRELLO SYNCHRONIZATION PROTOCOL — infra-sri

Author: Armand Amoussou (Armand_isds2021)
Project: infra-sri — Infrastructure as Code for SRI on GCP

---

## PURPOSE

This document defines the complete protocol for automated Trello board management. Claude must follow this protocol to create, update, move, and audit Trello cards based on the real state of the project (git history, code, .ops/ files).

---

## WORKSPACE AND ACCESS

- **Workspace URL:** https://trello.com/w/companyprojectentrepriseprojet
- **Credentials file:** `~/.ssh/access-tokens/access-tokens-trello-sri.json`
- **Board name:** infra-sri
- **Access mode:** Read credentials at runtime. NEVER store tokens in code or commit them.

### Credential Loading

```
1. Read ~/.ssh/access-tokens/access-tokens-trello-sri.json
2. Extract: api_key, token (and board_id if present)
3. Use Trello REST API: https://api.trello.com/1/
4. Verify board access before any operation
```

---

## BOARD STRUCTURE

The board uses 6 lists in this exact order:

| # | List | Purpose |
|---|------|---------|
| 1 | Backlog | Identified tasks, not yet scheduled |
| 2 | To Do | Tasks ready for current sprint |
| 3 | Doing | Actively in progress |
| 4 | Code Review | Terraform code awaiting validation |
| 5 | Testing | Modules in terraform validate / plan check |
| 6 | Done | Fully completed, validated, committed |

---

## INITIAL BOARD SETUP (Phase 8 — First Execution)

On first run, Claude must:

### Step 0 — Board Cleanup (Mandatory First Action)

Before any setup, the board must be cleaned of all template-generated content:

1. Connect to the Trello workspace.
2. If the board "infra-sri" already exists (e.g., created from a Trello template):
   a. **List all existing lists.** Identify any list that is NOT one of the 6 defined lists (Backlog, To Do, Doing, Code Review, Testing, Done).
   b. **Archive all template-generated cards.** Move every pre-existing card to archive. Do NOT delete — archive only.
   c. **Archive all non-standard lists.** Any list not matching the 6 defined names must be archived.
   d. **Remove all template labels** that do not match the label convention in `config.json`.
   e. **Remove board description** if it contains template boilerplate.
3. After cleanup, verify: the board has ZERO cards and ZERO non-standard lists.
4. Log the cleanup action: `"Board cleaned: [N] cards archived, [N] lists archived, [N] labels removed."`

**Why:** Trello board templates populate the board with sample cards, sample lists, and sample labels that pollute the real project tracking. The board must start clean to ensure `config.json` is the sole source of truth for structure.

### Step 1 — Create Board and Lists

1. If the board does not exist, create it in the workspace.
2. Verify or create all 6 lists in the exact order defined above.
3. Verify no extra lists remain (cleanup should have handled this, but double-check).
4. Verify the list order matches the config (Backlog first, Done last).

### Step 2 — Create Labels

Create labels following the convention in `config.json`:

| Color | Meaning |
|-------|---------|
| Red | Critical / Blocker |
| Orange | High Priority |
| Yellow | Medium Priority |
| Green | Validated / Done |
| Blue | Module Development |
| Purple | Documentation |
| Pink | Testing / Validation |
| Sky | CI/CD / Configuration |
| Lime | Refactoring / Cleanup |
| Black | Blocked / Needs Decision |

### Step 3 — Create Initial Cards

For each module listed in `config.json` → `modules_to_track`, create a card in **Backlog** with the standard card template:

```
TASK ID     : SRI-XXX
MODULE      : [module name]
CATEGORY    : [Module / Config / Docs / CI-CD]
COMPLEXITY  : [Low / Medium / High]
SOURCE      : MASTER-EXECUTION.md

SUMMARY
[One sentence: what this task delivers]

ACCEPTANCE CRITERIA
- [ ] Module files created (main.tf, variables.tf, outputs.tf, versions.tf, README.md)
- [ ] terraform fmt passes
- [ ] terraform validate passes
- [ ] Wired into all 3 environments
- [ ] Variables and outputs documented
- [ ] No hardcoded values
- [ ] Committed with descriptive message

TECHNICAL NOTES
[Dependencies, constraints, design decisions]

DEFINITION OF DONE
- [ ] Code complete
- [ ] Verified (fmt + validate)
- [ ] Documented (README)
- [ ] Committed
- [ ] Pushed to feature branch
```

### Step 4 — Priority Assignment

Apply labels based on module priority from CLAUDE.md:

| Priority | Modules | Label |
|----------|---------|-------|
| P0 — Critical | project-apis, networking, iam | Red |
| P1 — High | secrets, database, storage, registry | Orange |
| P2 — Medium | compute, scheduler | Yellow |
| P3 — Standard | logging, monitoring | Blue |
| P4 — Support | docs, cicd, pre-commit, tracking | Sky |

---

## ONGOING SYNCHRONIZATION PROTOCOL

After initial setup, Claude must synchronize Trello at key moments:

### When to Sync

1. **After each module commit** — move card from current list to next appropriate list.
2. **After terraform validate passes** — move card to Testing.
3. **After full verification** — move card to Done.
4. **At session start** — read board state, compare with .ops/, detect drift.
5. **At session end** — update all cards with latest state.

### Card Movement Rules

| Event | From | To |
|-------|------|----|
| Module work started | Backlog / To Do | Doing |
| Code written, not yet validated | Doing | Doing (update description) |
| terraform fmt + validate pass | Doing | Code Review |
| Integration check passes | Code Review | Testing |
| Full verification + commit | Testing | Done |
| Issue found in Done card | Done | Doing / Testing |

### Card Update Protocol

When updating a card, add to the description:

```
RELATED COMMITS
[hash] [date] — [commit message]

LAST ACTIVITY
[date] — [what was done]
```

---

## GIT-TRELLO CROSS-REFERENCE

Claude must maintain a mapping between git commits and Trello cards:

1. Read `git log --oneline` for all commits.
2. For each commit, identify the module it belongs to.
3. Find the corresponding Trello card.
4. Add the commit hash and message to the card's "Related Commits" section.
5. If no card exists for a commit's module, create one.

---

## AUDIT PROTOCOL

At each synchronization, Claude must check:

1. Every module in `config.json → modules_to_track` has a card.
2. No card is in "Done" without proof (commit hash + validate pass).
3. No card is in "Doing" if no recent commit exists for that module.
4. Card descriptions match the actual state of the code.
5. Labels are consistent with priority.
6. No duplicate cards exist.

### Audit Report Card

After each audit, create or update a card in Done:

```
AUDIT — infra-sri Board Sync — [YYYY-MM-DD]

Cards created    : [N]
Cards moved      : [N]
Cards updated    : [N]
Anomalies found  : [N]
Board state      : [consistent / drift detected]

Next sprint top 5:
1. [task] — [reason]
2. [task] — [reason]
3. [task] — [reason]
4. [task] — [reason]
5. [task] — [reason]
```

---

## PRODUCT BACKLOG INTAKE

### Purpose

The folder `.trello/product-backlog/` contains ongoing demands, feature requests, corrections, and requirements that arrive throughout the project lifecycle. Claude must process this folder at every synchronization.

### Processing Protocol

At every sync (session start, after implementation, session end):

1. **Scan** all `.md` files in `.trello/product-backlog/`.
2. **Extract** actionable items from each file.
3. **Cross-reference** with existing Trello cards (fuzzy match on title, 85% threshold).
4. For each NEW item:
   - Create a Trello card in "Backlog" using the standard card template.
   - Apply priority label based on keywords or explicit `PRIORITY:` marker.
   - Reference the source file in the card description.
5. For each EXISTING item:
   - Update the card description with new context if the demand file adds information.
6. **Mark processed** sections in the source file by appending `<!-- PROCESSED: YYYY-MM-DD -->`.
7. **Never delete** demand files — they are the audit trail.

### Demand Files in Trello

Demand files create cards in "Backlog". From there, the normal Trello flow applies:
- Backlog → To Do (sprint planning)
- To Do → Doing (work starts)
- Doing → Code Review → Testing → Done (standard flow)

Claude must re-scan the demand folder regularly to catch:
- New files added by the user.
- Updated files with new demands.
- Demands that were implemented but not yet moved to Done.

---

## ABSOLUTE RULES

1. **Never delete a Trello card.** Move or archive only.
2. **Never mark Done without proof.** Commit hash + validation required.
3. **Never store credentials in code.** Read from external file only.
4. **Never invent tasks.** Every card must trace to MASTER-EXECUTION.md, git history, or CLAUDE.md.
5. **All card content in English.** Matches project language policy.
6. **Sync .ops/ and Trello together.** They must always agree.
7. **Authorship:** All cards reference Armand Amoussou (Armand_isds2021).
