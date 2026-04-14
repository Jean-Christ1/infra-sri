# Plan de correction complet — infra-sri

> Objectif : rendre le code 100 % déployable avec les vrais SAs fournis par l'admin Manitou, sur Shared VPC, avec pipelines Azure DevOps et GitLab CI en parallèle, structurés en entreprise.

---

## Table des matières

1. [Vue d'ensemble — 8 blockers + warnings à corriger](#1-vue-densemble)
2. [Structure cible du repo après correction](#2-structure-cible)
3. [Phase 1 — Refactor IAM (data sources au lieu de création)](#phase-1)
4. [Phase 2 — Câblage des vrais SAs dans chaque environnement](#phase-2)
5. [Phase 3 — Support Shared VPC](#phase-3)
6. [Phase 4 — Password DB + Secret Manager (random_password + version)](#phase-4)
7. [Phase 5 — Injection des env vars secrètes dans Cloud Run](#phase-5)
8. [Phase 6 — Private Services Access (Cloud SQL)](#phase-6)
9. [Phase 7 — Azure DevOps pipeline structuré](#phase-7)
10. [Phase 8 — GitLab CI pipeline structuré](#phase-8)
11. [Phase 9 — Finitions (versions pinnées, naming, bootstrap)](#phase-9)
12. [Ordre d'exécution](#ordre-exécution)
13. [Checklist de validation avant déploiement](#checklist-validation)

---

<a name="1-vue-densemble"></a>
## 1. Vue d'ensemble — ce qu'il faut corriger

| # | Sévérité | Blocker | Phase |
|---|---|---|---|
| 1 | P0 | Pipeline Azure DevOps inexistant | Phase 7 |
| 2 | P0 | IAM module crée des SAs au lieu d'utiliser ceux de l'admin | Phase 1 |
| 3 | P0 | Mauvais SA attaché à Cloud Run (et autres modules) | Phase 2 |
| 4 | P0 | `create_vpc = true` incompatible Shared VPC | Phase 3 |
| 5 | P0 | Secrets sans valeurs (pas de `secret_version`) | Phase 4 |
| 6 | P0 | Password DB en dur `CHANGE_ME_VIA_SECRET_MANAGER` | Phase 4 |
| 7 | P0 | Env vars secrètes non câblées au Cloud Run | Phase 5 |
| 8 | P0 | Pas de Private Services Access pour Cloud SQL | Phase 6 |
| W1 | P1 | Provider version non pinnée | Phase 9 |
| W2 | P1 | Bucket state dev nommé incohérent | Phase 9 |
| W3 | P1 | Bootstrap ne configure pas prod | Phase 9 |
| W4 | P1 | `projectIamAdmin` plus nécessaire | Phase 1 |

---

<a name="2-structure-cible"></a>
## 2. Structure cible du repo après correction

```
infra-sri/
├── .azure-pipelines/                       # NEW — pipeline Azure DevOps modulaire
│   ├── azure-pipelines.yml                 # Orchestrateur racine (court, 30-50 lignes)
│   ├── templates/
│   │   ├── stages/
│   │   │   ├── validate-stage.yml
│   │   │   ├── security-stage.yml
│   │   │   ├── plan-stage.yml
│   │   │   └── apply-stage.yml
│   │   ├── jobs/
│   │   │   ├── terraform-fmt-job.yml
│   │   │   ├── terraform-validate-job.yml
│   │   │   ├── terraform-plan-job.yml
│   │   │   ├── terraform-apply-job.yml
│   │   │   ├── gitleaks-scan-job.yml
│   │   │   └── tfsec-scan-job.yml
│   │   └── steps/
│   │       ├── gcp-wif-auth.yml
│   │       ├── terraform-setup.yml
│   │       └── terraform-init.yml
│   └── variables/
│       ├── common.yml
│       ├── dev.yml
│       ├── rec.yml
│       └── prd.yml
│
├── .gitlab/                                # ENHANCED — structure modulaire GitLab
│   └── ci/
│       ├── variables.yml
│       ├── validate.yml
│       ├── security.yml
│       ├── plan.yml
│       └── apply.yml
├── .gitlab-ci.yml                          # Juste des `include:` — court
│
├── modules/
│   ├── iam/                                # REFACTOR — data sources uniquement
│   ├── networking/                         # REFACTOR — support Shared VPC
│   ├── database/                           # ENHANCE — random_password + secret_version
│   ├── secrets/                            # ENHANCE — secret_version support
│   ├── compute/                            # ENHANCE — câblage env vars secrètes
│   └── ... (autres modules inchangés)
│
├── environments/
│   ├── dev/                                # UPDATE — SA emails admin + Shared VPC vars
│   ├── rec/
│   └── prd/
│
├── bootstrap/                              # UPDATE — prod inclus
│
└── docs/
    └── draft/                              # Brouillons de travail
        ├── PERMISSIONS-DRAFT.md
        ├── EXPLANATIONS-DRAFT.md
        ├── TABLES-DRAFT.md
        └── FIX-PLAN.md (ce fichier)
```

---

<a name="phase-1"></a>
## Phase 1 — Refactor IAM (data sources au lieu de création)

### Objectif
Ne plus créer de Service Accounts via Terraform. Référencer ceux de l'admin via `data "google_service_account"`.

### Changements

**1.1 — `modules/iam/main.tf` — remplacer création par lecture**

Remplacer :
```hcl
resource "google_service_account" "service_accounts" {
  for_each     = var.service_accounts
  account_id   = "${var.naming_prefix}-sa-${each.key}"
  ...
}
```

Par :
```hcl
data "google_service_account" "service_accounts" {
  for_each   = var.service_account_emails
  account_id = each.value
  project    = var.project_id
}
```

**1.2 — Supprimer `google_project_iam_member.project_roles`**

L'admin gère les rôles project-level. Terraform ne touche plus. Supprimer lignes 27-47 de `modules/iam/main.tf`.

**1.3 — Supprimer `google_service_account_iam_member.deploy_acts_as_app`**

L'admin a déjà accordé `iam.serviceAccountUser` à `sa-{env}-ado-devops` sur `sa-{env}-run-ops`. Supprimer le bloc.

**1.4 — `modules/iam/variables.tf` — simplifier**

```hcl
variable "project_id" {
  type = string
}

variable "service_account_emails" {
  description = "Map of SA keys to email addresses (provided by admin)"
  type        = map(string)
  # Exemple: { runtime = "sa-man-np-run-ops@...", cicd = "sa-man-np-ado-devops@..." }
}
```

**1.5 — `modules/iam/outputs.tf`**

```hcl
output "service_account_emails" {
  value = { for k, sa in data.google_service_account.service_accounts : k => sa.email }
}
```

### Fichiers modifiés
- `modules/iam/main.tf` (réécriture)
- `modules/iam/variables.tf` (simplification)
- `modules/iam/outputs.tf` (adaptation)
- `modules/iam/README.md` (update)

---

<a name="phase-2"></a>
## Phase 2 — Câblage des vrais SAs dans chaque environnement

### Objectif
Chaque environnement passe les emails réels des SAs de l'admin au module IAM et propage aux modules downstream.

### Changements

**2.1 — `environments/dev/variables.tf` et `environments/rec/variables.tf`**

```hcl
variable "runtime_sa_email" {
  default = "sa-man-np-run-ops@man-prj-sri-np.iam.gserviceaccount.com"
}

variable "cicd_sa_email" {
  default = "sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com"
}
```

**2.2 — `environments/prd/variables.tf`**

```hcl
variable "runtime_sa_email" {
  default = "sa-man-p-run-ops@man-prj-sri-p.iam.gserviceaccount.com"
}

variable "cicd_sa_email" {
  default = "sa-man-p-ado-devops@man-prj-sri-p.iam.gserviceaccount.com"
}
```

**2.3 — `environments/{dev,rec,prd}/main.tf`**

Remplacer les appels de modules pour utiliser les vrais SA :

```hcl
module "iam" {
  source     = "../../modules/iam"
  project_id = var.project_id
  service_account_emails = {
    runtime = var.runtime_sa_email
    cicd    = var.cicd_sa_email
  }
}

module "compute" {
  service_account_email = module.iam.service_account_emails["runtime"]
  ...
}

module "registry" {
  writer_service_account_emails = {
    cicd = module.iam.service_account_emails["cicd"]
  }
  ...
}

module "secrets" {
  app_service_account_email = module.iam.service_account_emails["runtime"]
  ...
}

module "storage" {
  viewer_service_account_emails = {
    runtime = module.iam.service_account_emails["runtime"]
  }
  ...
}
```

### Note sur le scheduler
L'admin a donné `roles/run.invoker` à `sa-run-ops`. On peut réutiliser ce même SA pour déclencher Cloud Run via Scheduler, OU demander à l'admin un 3e SA dédié.

### Fichiers modifiés
- `environments/{dev,rec,prd}/variables.tf`
- `environments/{dev,rec,prd}/main.tf`

---

<a name="phase-3"></a>
## Phase 3 — Support Shared VPC

### Objectif
Le VPC n'est PAS créé dans le service project. On référence celui du host project.

### Changements

**3.1 — `modules/networking/main.tf` — passer en mode consommation**

```hcl
data "google_compute_network" "shared_vpc" {
  name    = var.shared_vpc_name
  project = var.shared_vpc_host_project_id
}

data "google_compute_subnetwork" "shared_subnet" {
  name    = var.shared_subnet_name
  region  = var.region
  project = var.shared_vpc_host_project_id
}

resource "google_vpc_access_connector" "connector" {
  name          = "${var.naming_prefix}-vpcconn"
  project       = var.project_id
  region        = var.region
  ip_cidr_range = var.connector_cidr
  network       = data.google_compute_network.shared_vpc.name
  ...
}
```

**3.2 — Supprimer `google_compute_network.vpc` et `google_compute_subnetwork.subnet`**

Ces ressources n'ont plus lieu d'être. L'admin gère ça dans le host project.

**3.3 — Firewalls**

Supprimer les 2 firewalls du code et documenter comme à créer côté admin dans le host project.

**3.4 — `modules/networking/variables.tf`**

```hcl
variable "shared_vpc_host_project_id" {
  description = "GCP project ID of the Shared VPC host"
  type        = string
}

variable "shared_vpc_name" {
  description = "Name of the shared VPC in the host project"
  type        = string
}

variable "shared_subnet_name" {
  description = "Name of the shared subnet in the host project"
  type        = string
}
```

Supprimer `create_vpc`, `existing_vpc_self_link`, `existing_vpc_name`, `subnet_cidr`.

**3.5 — `environments/{dev,rec,prd}/variables.tf` et `main.tf`**

Non-prod (dev, rec) :
```hcl
variable "shared_vpc_host_project_id" {
  default = "man-host-project-non--3e952e05"
}
```

Prod :
```hcl
variable "shared_vpc_host_project_id" {
  default = "man-host-project-prod-0cdde83e"
}
```

Pour `shared_vpc_name` et `shared_subnet_name` : à remplir après réponse admin.

### Dépendances externes (admin Manitou)
- Communiquer : nom VPC, nom subnet, région, CIDR
- Accorder `roles/compute.networkUser` sur le subnet aux SAs de déploiement
- Confirmer que Private Services Access est en place

---

<a name="phase-4"></a>
## Phase 4 — Password DB + Secret Manager

### Objectif
Générer un password aléatoire à chaque apply, le stocker dans Secret Manager, l'utiliser pour créer l'utilisateur Cloud SQL.

### Changements

**4.1 — `modules/database/main.tf`**

```hcl
resource "random_password" "db_password" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "google_sql_user" "app" {
  name     = var.db_user
  instance = google_sql_database_instance.main.name
  password = random_password.db_password.result
}
```

**4.2 — `modules/database/outputs.tf`**

```hcl
output "db_password" {
  value     = random_password.db_password.result
  sensitive = true
}

output "private_ip_address" {
  value = google_sql_database_instance.main.private_ip_address
}
```

**4.3 — `modules/database/versions.tf`**

```hcl
required_providers {
  random = {
    source  = "hashicorp/random"
    version = "~> 3.5"
  }
}
```

**4.4 — Supprimer `variable "db_password"` de `modules/database/variables.tf`**

**4.5 — `modules/secrets/main.tf`**

```hcl
resource "google_secret_manager_secret_version" "versions" {
  for_each    = var.secret_values
  secret      = google_secret_manager_secret.secrets[each.key].id
  secret_data = each.value
}
```

**4.6 — `modules/secrets/variables.tf`**

```hcl
variable "secret_values" {
  description = "Map of secret keys to their initial values"
  type        = map(string)
  sensitive   = true
  default     = {}
}
```

**4.7 — `modules/secrets/outputs.tf`**

```hcl
output "secret_ids" {
  value = { for k, s in google_secret_manager_secret.secrets : k => s.secret_id }
}
```

**4.8 — `environments/{dev,rec,prd}/main.tf`**

```hcl
module "secrets" {
  ...
  secret_values = {
    "db-password" = module.database.db_password
    "db-host"     = module.database.private_ip_address
    "db-user"     = var.db_user
    "db-name"     = var.db_name
  }
}
```

### Note importante
Les secrets métier (`gemini-api-key`, `news-api-key`) ne sont PAS générés automatiquement. L'équipe SRI les injectera manuellement dans Secret Manager après le premier apply, via `gcloud secrets versions add`.

---

<a name="phase-5"></a>
## Phase 5 — Injection env vars secrètes dans Cloud Run

### Changements

**5.1 — `environments/{dev,rec,prd}/main.tf`**

```hcl
module "compute" {
  source = "../../modules/compute"
  ...

  environment_variables = {
    GCP_PROJECT_ID       = var.project_id
    VERTEX_AI_PROJECT    = var.project_id
    VERTEX_AI_LOCATION   = var.region
    VERTEX_AI_MODEL      = "gemini-2.0-flash"
    DB_HOST              = module.database.private_ip_address
    DB_PORT              = "5432"
    DB_NAME              = var.db_name
    DB_USER              = var.db_user
    LLM_PROVIDER         = "vertex_ai"
    ENVIRONMENT          = var.environment
    LOG_LEVEL            = var.environment == "prd" ? "INFO" : "DEBUG"
  }

  secret_environment_variables = {
    DB_PASSWORD = {
      secret_id = module.secrets.secret_ids["db-password"]
      version   = "latest"
    }
    APP_SECRET_KEY = {
      secret_id = module.secrets.secret_ids["app-secret-key"]
      version   = "latest"
    }
    NEWS_API_KEY = {
      secret_id = module.secrets.secret_ids["news-api-key"]
      version   = "latest"
    }
  }
}
```

---

<a name="phase-6"></a>
## Phase 6 — Private Services Access (Cloud SQL)

### Recommandation : Option A

Confirmer avec l'admin que PSA est configuré dans le host project. Si oui, rien à faire côté notre code.

Le PSA peering est configuré UNE FOIS par l'admin :
```hcl
# Côté admin, pas nous
resource "google_compute_global_address" "private_ip_range" {
  project = "man-host-project-non--3e952e05"
  ...
}
resource "google_service_networking_connection" "private_services" {
  network = "projects/man-host-project-non--3e952e05/global/networks/<shared-vpc>"
  ...
}
```

### Option B (si admin délègue)

Ajouter dans `modules/networking/main.tf` :
```hcl
resource "google_compute_global_address" "private_ip_range" {
  name          = "${var.naming_prefix}-psa-range"
  project       = var.shared_vpc_host_project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = data.google_compute_network.shared_vpc.id
}

resource "google_service_networking_connection" "psa" {
  network                 = data.google_compute_network.shared_vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_range.name]
}
```

---

<a name="phase-7"></a>
## Phase 7 — Azure DevOps pipeline structuré

### Structure complète

```
.azure-pipelines/
├── azure-pipelines.yml
├── templates/
│   ├── stages/
│   │   ├── validate-stage.yml
│   │   ├── security-stage.yml
│   │   ├── plan-stage.yml
│   │   └── apply-stage.yml
│   ├── jobs/
│   │   ├── terraform-fmt-job.yml
│   │   ├── terraform-validate-job.yml
│   │   ├── terraform-plan-job.yml
│   │   ├── terraform-apply-job.yml
│   │   ├── gitleaks-scan-job.yml
│   │   └── tfsec-scan-job.yml
│   └── steps/
│       ├── gcp-wif-auth.yml
│       ├── terraform-setup.yml
│       └── terraform-init.yml
└── variables/
    ├── common.yml
    ├── dev.yml
    ├── rec.yml
    └── prd.yml
```

### Fichier racine `azure-pipelines.yml`

```yaml
trigger:
  branches:
    include: [ main, develop ]
  paths:
    include: [ modules/*, environments/*, bootstrap/* ]

pr:
  branches:
    include: [ main, develop ]

variables:
  - template: .azure-pipelines/variables/common.yml

stages:
  - template: .azure-pipelines/templates/stages/validate-stage.yml
  - template: .azure-pipelines/templates/stages/security-stage.yml
  - template: .azure-pipelines/templates/stages/plan-stage.yml
    parameters: { environment: dev }
  - template: .azure-pipelines/templates/stages/plan-stage.yml
    parameters: { environment: rec }
  - template: .azure-pipelines/templates/stages/plan-stage.yml
    parameters: { environment: prd }
  - template: .azure-pipelines/templates/stages/apply-stage.yml
    parameters: { environment: dev }
  - template: .azure-pipelines/templates/stages/apply-stage.yml
    parameters: { environment: rec }
  - template: .azure-pipelines/templates/stages/apply-stage.yml
    parameters: { environment: prd }
```

### `variables/common.yml`

```yaml
variables:
  - name: terraformVersion
    value: "1.9.0"
  - name: gcpRegion
    value: "europe-west1"
  - name: gcpWIFServiceConnection
    value: "gcp-wif-sri"
```

### `variables/dev.yml`

```yaml
variables:
  - name: projectId
    value: "man-prj-sri-np"
  - name: environment
    value: "dev"
  - name: stateBucket
    value: "mtu-sri-dev-tfstate"
  - name: cicdServiceAccount
    value: "sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com"
```

### `templates/steps/gcp-wif-auth.yml`

```yaml
steps:
  - task: GoogleCloudSdkTool@1
    displayName: "Auth GCP via Workload Identity Federation"
    inputs:
      scriptType: "bash"
      script: |
        gcloud auth login --brief --cred-file=$(workloadIdentityProviderConfigFile)
        gcloud config set project $(projectId)
```

### `templates/steps/terraform-setup.yml`

```yaml
steps:
  - task: TerraformInstaller@1
    inputs:
      terraformVersion: $(terraformVersion)
```

### `templates/steps/terraform-init.yml`

```yaml
parameters:
  - name: environment
    type: string

steps:
  - bash: |
      cd environments/${{ parameters.environment }}
      terraform init -input=false
    displayName: "Terraform Init — ${{ parameters.environment }}"
```

### `templates/jobs/terraform-fmt-job.yml`

```yaml
jobs:
  - job: terraform_fmt
    pool:
      vmImage: ubuntu-latest
    steps:
      - template: ../steps/terraform-setup.yml
      - bash: terraform fmt -check -recursive
```

### `templates/jobs/terraform-validate-job.yml`

```yaml
parameters:
  - name: environment
    type: string

jobs:
  - job: terraform_validate_${{ parameters.environment }}
    pool:
      vmImage: ubuntu-latest
    steps:
      - template: ../steps/terraform-setup.yml
      - bash: |
          cd environments/${{ parameters.environment }}
          terraform init -backend=false -input=false
          terraform validate
```

### `templates/jobs/terraform-plan-job.yml`

```yaml
parameters:
  - name: environment
    type: string

jobs:
  - job: terraform_plan_${{ parameters.environment }}
    pool:
      vmImage: ubuntu-latest
    steps:
      - template: ../../variables/${{ parameters.environment }}.yml
      - template: ../steps/gcp-wif-auth.yml
      - template: ../steps/terraform-setup.yml
      - template: ../steps/terraform-init.yml
        parameters: { environment: ${{ parameters.environment }} }
      - bash: |
          cd environments/${{ parameters.environment }}
          terraform plan -var-file=terraform.tfvars -out=plan.tfplan
      - task: PublishPipelineArtifact@1
        inputs:
          targetPath: environments/${{ parameters.environment }}/plan.tfplan
          artifact: "plan-${{ parameters.environment }}"
```

### `templates/jobs/terraform-apply-job.yml`

```yaml
parameters:
  - name: environment
    type: string

jobs:
  - deployment: terraform_apply_${{ parameters.environment }}
    pool:
      vmImage: ubuntu-latest
    environment: "gcp-${{ parameters.environment }}"
    strategy:
      runOnce:
        deploy:
          steps:
            - template: ../../variables/${{ parameters.environment }}.yml
            - template: ../steps/gcp-wif-auth.yml
            - template: ../steps/terraform-setup.yml
            - template: ../steps/terraform-init.yml
              parameters: { environment: ${{ parameters.environment }} }
            - download: current
              artifact: "plan-${{ parameters.environment }}"
            - bash: |
                cd environments/${{ parameters.environment }}
                cp $(Pipeline.Workspace)/plan-${{ parameters.environment }}/plan.tfplan ./
                terraform apply -input=false plan.tfplan
```

### `templates/jobs/gitleaks-scan-job.yml`

```yaml
jobs:
  - job: gitleaks
    pool:
      vmImage: ubuntu-latest
    steps:
      - bash: |
          wget https://github.com/gitleaks/gitleaks/releases/download/v8.18.0/gitleaks_8.18.0_linux_x64.tar.gz
          tar -xzf gitleaks_8.18.0_linux_x64.tar.gz
          ./gitleaks detect --source . --verbose
```

### `templates/jobs/tfsec-scan-job.yml`

```yaml
jobs:
  - job: tfsec
    pool:
      vmImage: ubuntu-latest
    steps:
      - bash: |
          curl -s https://raw.githubusercontent.com/aquasecurity/tfsec/master/scripts/install_linux.sh | bash
          tfsec .
```

### `templates/stages/validate-stage.yml`

```yaml
stages:
  - stage: Validate
    jobs:
      - template: ../jobs/terraform-fmt-job.yml
      - template: ../jobs/terraform-validate-job.yml
        parameters: { environment: dev }
      - template: ../jobs/terraform-validate-job.yml
        parameters: { environment: rec }
      - template: ../jobs/terraform-validate-job.yml
        parameters: { environment: prd }
```

### `templates/stages/security-stage.yml`

```yaml
stages:
  - stage: Security
    dependsOn: Validate
    jobs:
      - template: ../jobs/gitleaks-scan-job.yml
      - template: ../jobs/tfsec-scan-job.yml
```

### `templates/stages/plan-stage.yml`

```yaml
parameters:
  - name: environment
    type: string

stages:
  - stage: Plan_${{ parameters.environment }}
    dependsOn: Security
    condition: |
      or(
        and(eq('${{ parameters.environment }}', 'dev'), eq(variables['Build.SourceBranch'], 'refs/heads/develop')),
        and(eq('${{ parameters.environment }}', 'rec'), eq(variables['Build.SourceBranch'], 'refs/heads/develop')),
        and(eq('${{ parameters.environment }}', 'prd'), eq(variables['Build.SourceBranch'], 'refs/heads/main'))
      )
    jobs:
      - template: ../jobs/terraform-plan-job.yml
        parameters: { environment: ${{ parameters.environment }} }
```

### `templates/stages/apply-stage.yml`

```yaml
parameters:
  - name: environment
    type: string

stages:
  - stage: Apply_${{ parameters.environment }}
    dependsOn: Plan_${{ parameters.environment }}
    condition: succeeded()
    jobs:
      - template: ../jobs/terraform-apply-job.yml
        parameters: { environment: ${{ parameters.environment }} }
```

### Configuration Azure DevOps — à demander à l'admin

1. Service Connection type "Google Cloud" avec WIF configurée :
   - Workload identity pool existant côté GCP
   - Service account : `sa-man-np-ado-devops@...`
   - Nom service connection : `gcp-wif-sri`
2. Environments Azure DevOps :
   - `gcp-dev` : auto-approve
   - `gcp-rec` : approval manuel
   - `gcp-prd` : approval + reviewers obligatoires

---

<a name="phase-8"></a>
## Phase 8 — GitLab CI structuré (en parallèle)

### Structure

```
.gitlab/
└── ci/
    ├── variables.yml
    ├── validate.yml
    ├── security.yml
    ├── plan.yml
    └── apply.yml
```

### `.gitlab-ci.yml` racine

```yaml
include:
  - local: .gitlab/ci/variables.yml
  - local: .gitlab/ci/validate.yml
  - local: .gitlab/ci/security.yml
  - local: .gitlab/ci/plan.yml
  - local: .gitlab/ci/apply.yml

stages:
  - validate
  - security
  - plan
  - apply

default:
  image: hashicorp/terraform:1.9.0
  before_script:
    - apk add --no-cache bash curl jq
```

### `.gitlab/ci/variables.yml`

```yaml
variables:
  TF_VERSION: "1.9.0"
  TF_IN_AUTOMATION: "true"
  TF_INPUT: "false"
```

### `.gitlab/ci/validate.yml`

```yaml
.terraform-validate-template:
  stage: validate
  script:
    - cd environments/$ENVIRONMENT
    - terraform init -backend=false
    - terraform validate

validate:fmt:
  stage: validate
  script:
    - terraform fmt -check -recursive

validate:dev:
  extends: .terraform-validate-template
  variables: { ENVIRONMENT: dev }

validate:rec:
  extends: .terraform-validate-template
  variables: { ENVIRONMENT: rec }

validate:prd:
  extends: .terraform-validate-template
  variables: { ENVIRONMENT: prd }
```

### `.gitlab/ci/security.yml`

```yaml
security:gitleaks:
  stage: security
  image: zricethezav/gitleaks:latest
  script:
    - gitleaks detect --source . --verbose

security:tfsec:
  stage: security
  image: aquasec/tfsec:latest
  script:
    - tfsec .
```

### `.gitlab/ci/plan.yml`

```yaml
.terraform-plan-template:
  stage: plan
  script:
    - cd environments/$ENVIRONMENT
    - terraform init
    - terraform plan -var-file=terraform.tfvars -out=plan.tfplan
  artifacts:
    paths:
      - environments/$ENVIRONMENT/plan.tfplan
    expire_in: 1 day

plan:dev:
  extends: .terraform-plan-template
  variables: { ENVIRONMENT: dev }
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"

plan:rec:
  extends: .terraform-plan-template
  variables: { ENVIRONMENT: rec }
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"

plan:prd:
  extends: .terraform-plan-template
  variables: { ENVIRONMENT: prd }
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

### `.gitlab/ci/apply.yml`

```yaml
.terraform-apply-template:
  stage: apply
  script:
    - cd environments/$ENVIRONMENT
    - terraform init
    - terraform apply -input=false plan.tfplan
  when: manual

apply:dev:
  extends: .terraform-apply-template
  variables: { ENVIRONMENT: dev }
  needs: [plan:dev]
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"

apply:rec:
  extends: .terraform-apply-template
  variables: { ENVIRONMENT: rec }
  needs: [plan:rec]
  rules:
    - if: $CI_COMMIT_BRANCH == "develop"

apply:prd:
  extends: .terraform-apply-template
  variables: { ENVIRONMENT: prd }
  needs: [plan:prd]
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

---

<a name="phase-9"></a>
## Phase 9 — Finitions

### 9.1 Pinner les versions de provider

Dans `environments/{dev,rec,prd}/versions.tf` :
```hcl
required_providers {
  google      = { source = "hashicorp/google",      version = "~> 5.30" }
  google-beta = { source = "hashicorp/google-beta", version = "~> 5.30" }
  random      = { source = "hashicorp/random",      version = "~> 3.5" }
}
```

### 9.2 Harmoniser les noms de buckets state

Bucket dev `mtu-sri-dev-tfstate` vs `man-sri-*` pour rec/prd. Options :
- A : renommer dev — impose migration state
- B : accepter et documenter — **recommandé**

### 9.3 Bootstrap prod

`bootstrap/terraform.tfvars` :
```hcl
project_ids = ["man-prj-sri-np", "man-prj-sri-p"]
```

Créer le state bucket prod : `man-sri-prd-tfstate`.

### 9.4 Nettoyer le code mort

- `google_project_iam_member` dans `modules/iam`
- `create_vpc`, `existing_vpc_*`, `subnet_cidr`
- Firewalls

---

<a name="ordre-exécution"></a>
## Ordre d'exécution recommandé

### Étape 0 — Demandes à l'admin (en parallèle)
1. Nom du VPC partagé dans chaque host project
2. Nom du subnet à utiliser (dev/rec et prd)
3. Confirmation PSA en place
4. `roles/compute.networkUser` sur le subnet
5. Configurer Service Connection Azure DevOps avec WIF
6. Accorder rôles manquants (`TABLES-DRAFT.md`)

### Étape 1 — Refactor code (séquentiel)
1. Phase 1 : IAM data sources
2. Phase 2 : câblage vrais SAs
3. Phase 3 : Shared VPC
4. Phase 4 : password + secret versions
5. Phase 5 : env vars Cloud Run
6. Phase 6 : PSA (seulement si admin délègue)
7. Phase 9 : finitions

### Étape 2 — Pipelines
1. Phase 7 : Azure DevOps
2. Phase 8 : GitLab CI restructuré

### Étape 3 — Tests
1. `terraform fmt -recursive` clean
2. `terraform validate` pass sur 3 envs
3. `terraform plan` dev review
4. `terraform apply` dev manuel

---

<a name="checklist-validation"></a>
## Checklist de validation avant déploiement

### Code
- [ ] `terraform fmt -check -recursive` passe
- [ ] `terraform validate` passe sur dev, rec, prd
- [ ] Aucune référence à `google_service_account.service_accounts` dans `modules/iam`
- [ ] Aucune référence à `create_vpc`
- [ ] Chaînes `sa-man-np-run-ops`, `sa-man-np-ado-devops`, `sa-man-p-run-ops`, `sa-man-p-ado-devops` présentes
- [ ] `random_password` + `google_secret_manager_secret_version` présents
- [ ] `environment_variables` et `secret_environment_variables` passés au module compute
- [ ] Provider versions pinnées

### Admin
- [ ] Rôles manquants accordés (cf. `TABLES-DRAFT.md`)
- [ ] Subnet partagé avec service projects
- [ ] `compute.networkUser` accordé sur le subnet
- [ ] PSA en place
- [ ] Service Connection Azure DevOps configurée

### Pipeline
- [ ] `azure-pipelines.yml` + templates en place
- [ ] `.gitlab-ci.yml` restructuré via includes
- [ ] Stages validate + security passent
- [ ] Environments Azure DevOps créés avec approvals

### Déploiement
- [ ] Bootstrap prod exécuté
- [ ] Premier `terraform plan` dev review
- [ ] `terraform apply` dev succès
- [ ] Cloud Run dev déployé et accessible
- [ ] Health check OK

---

## Estimation temps

| Phase | Effort |
|---|---|
| Phase 1 (IAM refactor) | 1h |
| Phase 2 (câblage SAs) | 1h |
| Phase 3 (Shared VPC) | 2h |
| Phase 4 (password + secrets) | 1.5h |
| Phase 5 (env vars Cloud Run) | 1h |
| Phase 6 (PSA) | 0.5h à 1.5h |
| Phase 7 (Azure DevOps) | 3h |
| Phase 8 (GitLab CI restructure) | 1h |
| Phase 9 (finitions) | 1h |
| Tests et itérations | 3h |
| **Total** | **~15h** |

---

## Risques et points de vigilance

1. Réponse admin Manitou — bloquant si pas de retour rapide
2. Org policies — tester en dry-run
3. WIF Azure DevOps — config complexe, prévoir temps debug
4. Migration state — `terraform state mv` possible si restructuration
5. Secrets métier — injection manuelle post-apply via `gcloud secrets versions add`
