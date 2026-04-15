# Git Workflow

## Branch Strategy (GitFlow)

```
main ──────────────────────────────────────────── production-ready
  └── develop ─────────────────────────────────── integration branch
        ├── feature/infrastructure-foundation ─── module implementation
        ├── feature/module-update-xxx ─────────── module updates
        └── feature/fix-xxx ───────────────────── bug fixes
```

### Branch Rules

| Branch    | Purpose                    | Merges from     | Merges to | Protection |
|-----------|----------------------------|-----------------|-----------|------------|
| `main`    | Production-ready code      | `develop`       | -         | Protected  |
| `develop` | Integration and testing    | `feature/*`     | `main`    | Protected  |
| `feature/*` | Working branches         | -               | `develop` | None       |

## Commit Conventions

- **Language:** English only
- **Mood:** Imperative (e.g., "Add networking module", not "Added" or "Adds")
- **Scope:** One logical change per commit (one module = one commit)
- **Author:** Armand_isds2021 &lt;kouassiarmand.amoussou@gmail.com&gt;

### Examples

```
Add project scaffolding and directory structure
Add remote state backend configuration
Add API activation module
Add networking module (VPC, subnets, firewall)
Add IAM module (service accounts and roles)
Fix integration issues across environments
Update README and add CHANGELOG
```

## Merge Request Process

1. Create a feature branch from `develop`
2. Implement changes with atomic commits
3. Run pre-commit checks (`terraform fmt`, `terraform validate`, gitleaks)
4. Push feature branch to remote
5. Create a Merge Request targeting `develop`
6. Fill in the MR template (checklist, plan output)
7. CI/CD pipeline runs validation and security checks
8. Review and approve
9. Merge with `--no-ff` to preserve branch history

## Pre-Commit Checks

Before every commit, the following must pass:

1. `terraform fmt -check -recursive` — zero formatting changes
2. `terraform validate` — zero errors
3. No secrets or credentials detected (gitleaks)
4. No trailing whitespace

Install pre-commit hooks:

```bash
pip install pre-commit
pre-commit install
```

## Release Process

1. All features merged to `develop`
2. Full integration validation on `develop`
3. Create MR from `develop` to `main`
4. Review terraform plan for production
5. Merge to `main`
6. Tag the release: `git tag -a v1.0.0 -m "Initial infrastructure release"`
