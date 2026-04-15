# Product Backlog — Ongoing Demands and Requirements

Author: Armand Amoussou (Armand_isds2021)

---

## Purpose

This folder contains evolving project demands, feature requests, corrections, and requirements that emerge during the project lifecycle. These files are the **input queue** for the Trello board — they feed the Backlog, To Do, and sprint planning.

Unlike `.prompte-pro/` which contains execution prompts (HOW to work), this folder contains **WHAT to work on** (demands, specs, requirements that arrive over time).

---

## How It Works

### Writing Demands

Place `.md` files in this folder. Each file can contain:
- A single focused demand (preferred).
- A list of related demands grouped by theme.
- Raw notes, ideas, or requirements from stakeholders.

File naming: `YYYY-MM-DD-<topic>.md` or `<topic>.md`.

There is no strict format — write freely. Claude will parse and structure the content.

### Automatic Processing

Every time an execution prompt runs (RESUME-EXECUTION, AUDIT-COMPLET, or any prompt that interacts with Trello), Claude will:

1. **Scan** every `.md` file in this folder.
2. **Extract** actionable items (demands, features, bugs, improvements).
3. **Cross-reference** with existing Trello cards to avoid duplicates.
4. **Create new cards** in the Trello "Backlog" list for items not yet tracked.
5. **Update existing cards** if a demand adds context to an already-tracked item.
6. **Mark processed items** by appending `<!-- PROCESSED: YYYY-MM-DD -->` at the end of processed sections.

### Trello Integration

New demands flow into Trello as follows:

```
.trello/product-backlog/*.md
        │
        ▼
   Claude reads & parses
        │
        ▼
   Cross-reference with Trello board
        │
        ├── New demand → Create card in "Backlog"
        ├── Existing demand → Update card description
        └── Completed demand → Verify card is in "Done"
```

### Priority Assignment

Claude assigns initial priority based on keywords:
- "urgent", "critical", "blocker", "security" → Red label
- "important", "required", "must", "nécessaire" → Orange label
- "should", "devrait", "improvement" → Yellow label
- Default → Blue label

The user can override priority by writing `PRIORITY: HIGH/MEDIUM/LOW` in the demand file.

---

## Rules

1. **Never delete files** from this folder. Processed files stay for traceability.
2. **Never modify user-written content.** Claude only appends processing markers.
3. **Always cross-reference** before creating a Trello card. No duplicates.
4. **Demands are not prompts.** This folder says WHAT to do. `.prompte-pro/` says HOW.
