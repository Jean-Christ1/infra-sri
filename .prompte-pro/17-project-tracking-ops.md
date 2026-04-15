# Prompt 17 — Project Tracking and .ops/ Management

## Objective

Initialize and configure the `.ops/` project tracking system for session continuity, progress monitoring, and interruption recovery. This system ensures that any session (Claude Code, Claude Desktop, or manual) can resume work exactly where the previous session left off.

---

## Context

- **Prerequisites:** Prompts 01-16 provide the implementation work. This prompt tracks that work.
- **Depends on:** `CLAUDE.md` (authorship, module list, phases).
- **Outputs:** `.ops/progress-tracker.md`, `.ops/interruption-recovery.md`, `.ops/STATUS.md`.

---

## Instructions

### Step 1 — Verify .ops/ Structure

1. Confirm the `.ops/` directory exists at the project root.
2. Confirm these 3 files exist:
   - `.ops/progress-tracker.md`
   - `.ops/interruption-recovery.md`
   - `.ops/STATUS.md`
3. If any file is missing, create it using the templates defined below.

### Step 2 — Read Current Project State

1. Read `CLAUDE.md` to extract the module list and phase definitions.
2. Run `git log --oneline` to determine what has been committed.
3. Run `git branch -a` to determine current branch structure.
4. Run `terraform fmt -check -recursive` to assess code quality.
5. Check which modules have files in `modules/` directory.
6. Check which environments have files in `environments/` directory.

### Step 3 — Update progress-tracker.md

Based on Step 2 findings, update:

1. **Global Status table** — update module counts, completion percentage.
2. **Phase Progress table** — mark each phase as PENDING, IN_PROGRESS, or COMPLETE.
3. **Module Status table** — update each module row with current state.
4. **Last Checkpoint** — set to current date, last file, next task.
5. **Session Log** — append a new entry for this session.

### Step 4 — Update interruption-recovery.md

1. Set **Current phase** to the actual current phase.
2. Set **Current task** to the exact next action needed.
3. Set **Branch** to the current git branch.
4. Set **Last commit** to the most recent commit hash and message.
5. Update **Known Blockers** if any new blockers are identified.

### Step 5 — Update STATUS.md

1. Update the **progress bar** to reflect actual completion.
2. Update each **phase status** line.
3. Update the **module-by-module status** tables — fill in each cell with the appropriate symbol.
4. Update **environment status** table.
5. Update **infrastructure components** table.
6. Update **quality metrics** with actual measured values.

---

## Verification Checklist

- [ ] `.ops/` directory exists with exactly 3 files.
- [ ] `progress-tracker.md` reflects actual git history and code state.
- [ ] `interruption-recovery.md` contains the exact next action for the next session.
- [ ] `STATUS.md` module-by-module tables match actual file existence.
- [ ] Session log has a new entry for this session.
- [ ] All dates are absolute (YYYY-MM-DD HH:MM UTC), never relative.
- [ ] Completion percentage is mathematically accurate.

---

## Session Protocol

### At Session Start

```
1. Read .ops/progress-tracker.md
2. Read .ops/interruption-recovery.md
3. Read .ops/STATUS.md
4. Compare with actual git state
5. Output PROJECT STATE SUMMARY before any work
```

### At Session End

```
1. Update .ops/progress-tracker.md with work done
2. Update .ops/interruption-recovery.md with next action
3. Update .ops/STATUS.md with current module states
4. Commit: "Update project tracking (.ops/)"
```

---

## Git Operations

**Commit message:** `"Add project tracking system (.ops/)"`

**Files to stage:**
- `.ops/progress-tracker.md`
- `.ops/interruption-recovery.md`
- `.ops/STATUS.md`

---

## What NOT To Do

- Do NOT create additional files in `.ops/` beyond the 3 defined files.
- Do NOT use relative dates ("yesterday", "last week") — always absolute dates.
- Do NOT mark a module as COMPLETE without proof (commit hash + validation).
- Do NOT guess the project state — read git log and file system.
- Do NOT duplicate information already in `CHANGELOG.md`.
