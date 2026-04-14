# Azure DevOps Pipeline — infra-sri

## Layout

```
.azure-pipelines/
├── azure-pipelines.yml          # Orchestrator (root, entry point)
├── variables/
│   ├── common.yml               # Shared across all environments
│   ├── dev.yml                  # Non-prod project + WIF values for dev
│   ├── rec.yml                  # Non-prod project + WIF values for rec
│   └── prd.yml                  # Prod project + WIF values for prd
└── templates/
    ├── stages/                  # One file per stage (validate/security/plan/apply)
    ├── jobs/                    # One file per job (fmt/validate/plan/apply/gitleaks/tfsec)
    └── steps/                   # Reusable step sequences (WIF auth, terraform init, setup)
```

## Authentication

Pipelines authenticate to GCP via **Workload Identity Federation**, using the
shared admin template `gcp/wif-auth.yaml@templates` (from
`TEMPLATE/pipeline-templates@refs/tags/v1.0`). No keys live on the agent.

Per-environment WIF parameters are defined in `variables/<env>.yml`:
- `azureServiceConnection` — Azure DevOps service connection name
- `gcpServiceAccount` — email of the GCP SA to impersonate (`sa-man-{np,p}-ado-devops`)
- `gcpWifProvider` — full provider resource path on GCP

## Stages

1. **Validate** — `terraform fmt -check` + `terraform validate` per env
2. **Security** — `gitleaks` + `tfsec`
3. **Plan_<env>** — `terraform plan` + publish artifact (`plan.tfplan`)
4. **Apply_<env>** — `terraform apply` consuming the plan artifact,
   gated by the Azure DevOps Environment `gcp-<env>`

Plan/Apply run on `develop` for dev/rec and on `main` for prd.

## Azure DevOps configuration checklist

Owned by the platform admin:
- Service connections `sa-man-np-sri-cicd` and `sa-man-p-sri-cicd`
- Environments `gcp-dev`, `gcp-rec`, `gcp-prd` (with approvals per tier)
- Repo resource alias `templates` pointing at `TEMPLATE/pipeline-templates`

## Author
Armand Amoussou (GitLab: `Armand_isds2021`)
