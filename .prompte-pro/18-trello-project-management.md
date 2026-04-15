# Prompt 18 — Trello Automated Project Management

## Objective

Set up and synchronize the Trello board for the infra-sri project. Create all cards from the module list, assign priorities, and establish an automated sync protocol between the git repository, `.ops/` tracking, and the Trello board. The board must reflect the real state of the project at all times.

---

## Context

- **Prerequisites:** Prompt 17 (.ops/ tracking must be initialized first).
- **Depends on:** `CLAUDE.md`, `.ops/STATUS.md`, `.trello/config.json`, `.trello/TRELLO-SYNC.md`.
- **Trello workspace:** https://trello.com/w/companyprojectentrepriseprojet
- **Credentials:** Read from `~/.ssh/access-tokens/access-tokens-trello-sri.json` at runtime.

---

## Instructions

### Step 1 — Load Credentials and Verify Access

1. Read the Trello credentials file: `~/.ssh/access-tokens/access-tokens-trello-sri.json`.
2. Extract `api_key` and `token` (and `board_id` if present).
3. Verify API access by calling `GET /1/members/me`.
4. If access fails, STOP and report the exact error.

### Step 2 — Board Cleanup (Mandatory First Action)

1. Read `.trello/config.json` for board configuration AND cleanup rules.
2. Search the workspace for a board named "infra-sri".
3. If the board already exists (e.g., from a Trello template):
   a. List all existing lists. Identify any list NOT in `config.json → board_cleanup → standard_lists`.
   b. Archive ALL pre-existing cards (template-generated content). Never delete — archive only.
   c. Archive ALL non-standard lists.
   d. Remove all labels not matching the label convention.
   e. Clear the board description if it contains template boilerplate.
   f. Log: `"Board cleaned: [N] cards archived, [N] lists archived, [N] labels removed."`
4. If the board does not exist, create it.
5. Verify or create all 6 lists in order: Backlog, To Do, Doing, Code Review, Testing, Done.
6. Create all labels from the label convention in `config.json`.
7. Verify: board has ZERO non-project cards and exactly 6 lists in correct order.

### Step 3 — Git History Analysis

1. Run `git log --oneline --all` to get the complete commit history.
2. For each commit, classify it by module based on file paths and commit message.
3. Group commits into task clusters (one cluster per module).
4. Determine each cluster's completion status:

| Evidence | Status |
|----------|--------|
| No commits for module | Backlog |
| Commits exist, no validation | Doing |
| terraform fmt + validate pass | Code Review |
| Integration check passes | Testing |
| Full verification + committed + pushed | Done |

### Step 4 — Cross-Reference with .ops/

1. Read `.ops/STATUS.md` for current module states.
2. Read `.ops/progress-tracker.md` for phase progress.
3. Compare `.ops/` state with git evidence.
4. If discrepancy: git evidence wins, update `.ops/` to match.

### Step 5 — Create Initial Cards

For each module in `config.json → modules_to_track`:

1. Check if a card already exists (fuzzy match on name, threshold 85%).
2. If no card exists, create one using the card template from `.trello/TRELLO-SYNC.md`.
3. Place the card in the correct list based on Step 3 status determination.
4. Apply the correct priority label based on module priority.
5. Add a "Definition of Done" checklist to every card.

### Step 6 — Enrich Existing Cards

For each card that already exists:

1. Update the description with latest commit hashes and dates.
2. Update the acceptance criteria checklist based on current state.
3. Move the card to the correct list if its status has changed.
4. Add any missing labels.

### Step 7 — Sort and Prioritize

1. Within each list, sort cards by priority: Red > Orange > Yellow > Blue > Sky.
2. Within same priority, sort by dependency order (foundation modules first).

### Step 8 — Generate Audit Report

Create a card in Done titled: `AUDIT — infra-sri Board Init — [YYYY-MM-DD]`

Include:
- Cards created count
- Cards moved count  
- Cards updated count
- Board state assessment
- Top 5 recommended next tasks
- Anomalies detected

### Step 9 — Update .ops/ to Reflect Trello State

1. Update `.ops/progress-tracker.md` with Trello sync timestamp.
2. Update `.ops/STATUS.md` to note Trello board is active.
3. Add session log entry.

---

## Ongoing Sync Protocol (After Initial Setup)

After the initial setup, every subsequent session must:

1. **At session start:** Read Trello board state, compare with `.ops/` and git.
2. **After each commit:** Update the relevant Trello card (add commit hash, move if needed).
3. **After terraform validate:** Move card to Testing.
4. **After full verification:** Move card to Done, check all DoD items.
5. **At session end:** Run audit, update all cards and `.ops/`.

---

## Verification Checklist

- [ ] Trello API access verified.
- [ ] Board "infra-sri" exists with 6 lists in correct order.
- [ ] All labels created and applied consistently.
- [ ] Every module in `config.json` has a corresponding card.
- [ ] No duplicate cards exist.
- [ ] Card placement matches actual project state (git + .ops/).
- [ ] Every card in Done has commit hash proof.
- [ ] Audit report card created.
- [ ] `.ops/` files updated to reflect Trello sync.
- [ ] No credentials stored in any project file.

---

## Git Operations

**Commit message:** `"Add Trello integration and initial board synchronization"`

**Files to stage:**
- `.trello/config.json`
- `.trello/TRELLO-SYNC.md`

**Note:** Trello operations (API calls) happen at runtime. Only the configuration files are committed.

---

## What NOT To Do

- Do NOT delete any Trello card — ever.
- Do NOT store API keys or tokens in any project file.
- Do NOT mark a card as Done without commit proof.
- Do NOT create cards for tasks not defined in MASTER-EXECUTION.md or CLAUDE.md.
- Do NOT hardcode the board ID, workspace URL, or credentials path in prompts.
- Do NOT create more than one card per module (no duplicates).
- Do NOT move cards based on assumptions — only on evidence (commits, validate output).
- Do NOT write to Trello without reading `.ops/` first.

---

## Absolute Rules

1. **Trello = mirror of reality.** The board shows what IS, not what SHOULD BE.
2. **Git is the source of truth.** If git says it's done, the card moves. If git says nothing, the card stays.
3. **.ops/ and Trello must agree.** If they diverge, investigate and reconcile.
4. **Credentials are sacred.** Read once, use in memory, never persist.
5. **Authorship:** All Trello activity attributed to Armand Amoussou (Armand_isds2021).
