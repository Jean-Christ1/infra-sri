# Brouillon — Tableaux simples des permissions

> Document regroupant tous les tableaux produits, copiés à l'identique.

---

## SECTION A — Déploiement de l'infra (Terraform)

### A.1 Non-prod `man-prj-sri-np`

| # | Rôle requis | Pourquoi on en a besoin | Statut |
|---|---|---|---|
| 1 | `roles/serviceusage.serviceUsageAdmin` | Activer les 12+ APIs GCP nécessaires (Compute, Cloud SQL, Secret Manager, AI Platform, Run, etc.) | ✅ via `editor` |
| 2 | `roles/compute.networkAdmin` | Créer/consommer VPC et subnet (réseau de base pour tout le reste) | ✅ via `editor` |
| 3 | `roles/compute.securityAdmin` | Créer les règles de firewall (allow-internal PostgreSQL, deny-all-ingress) | ✅ via `editor` |
| 4 | `roles/vpcaccess.admin` | Créer le Serverless VPC Access Connector (pont Cloud Run → VPC pour atteindre Cloud SQL privé) | ✅ via `editor` |
| 5 | `roles/cloudsql.admin` | Provisionner l'instance Cloud SQL Postgres 15 + bases + utilisateurs | ✅ explicite |
| 6 | `roles/storage.admin` | Créer les 3 buckets GCS (raw, artifacts, logs-archive) + bucket de state Terraform | ✅ explicite |
| 7 | `roles/secretmanager.admin` | Créer les 6 secrets (DB password, API keys, etc.) dans Secret Manager | ✅ explicite |
| 8 | `roles/artifactregistry.admin` | Créer le dépôt Docker pour stocker les images de l'app SRI | ✅ explicite |
| 9 | `roles/run.admin` | Déployer le service Cloud Run qui héberge l'app SRI | ✅ explicite |
| 10 | `roles/cloudscheduler.admin` | Créer le job Cloud Scheduler (déclencheur quotidien du batch de scoring) | ✅ explicite |
| 11 | `roles/logging.configWriter` | Créer les log sinks qui routent les logs vers le bucket d'archive | ❌ **manquant** |
| 12 | `roles/monitoring.admin` | Créer les alert policies (supervision du service et alertes d'incidents) | ✅ via `editor` |
| 13 | `roles/compute.networkUser` sur **subnet** du host | Consommer le subnet partagé du Shared VPC (Manitou n'autorise pas VPC dédié dans service project) | ❌ **manquant** |

**Demandes à l'admin pour non-prod : 2**
1. `roles/logging.configWriter`
2. Partage d'un subnet du host + `roles/compute.networkUser` dessus

---

### A.2 Prod `man-prj-sri-p`

| # | Rôle requis | Pourquoi on en a besoin | Statut |
|---|---|---|---|
| 1 | `roles/serviceusage.serviceUsageAdmin` | Activer les 12+ APIs GCP nécessaires (Compute, Cloud SQL, Secret Manager, AI Platform, Run, etc.) | ❌ **manquant** |
| 2 | `roles/compute.networkAdmin` | Créer/consommer VPC et subnet (réseau de base pour tout le reste) | ❌ **manquant** |
| 3 | `roles/compute.securityAdmin` | Créer les règles de firewall (allow-internal PostgreSQL, deny-all-ingress) | ❌ **manquant** |
| 4 | `roles/vpcaccess.admin` | Créer le Serverless VPC Access Connector (pont Cloud Run → VPC pour atteindre Cloud SQL privé) | ❌ **manquant** |
| 5 | `roles/cloudsql.admin` | Provisionner l'instance Cloud SQL Postgres 15 + bases + utilisateurs | ✅ explicite |
| 6 | `roles/storage.admin` | Créer les 3 buckets GCS (raw, artifacts, logs-archive) + bucket de state Terraform | ✅ explicite |
| 7 | `roles/secretmanager.admin` | Créer les 6 secrets (DB password, API keys, etc.) dans Secret Manager | ✅ explicite |
| 8 | `roles/artifactregistry.admin` | Créer le dépôt Docker pour stocker les images de l'app SRI | ✅ explicite |
| 9 | `roles/run.admin` | Déployer le service Cloud Run qui héberge l'app SRI | ❌ **manquant** (seulement `run.developer`, insuffisant pour créer/détruire un service) |
| 10 | `roles/cloudscheduler.admin` | Créer le job Cloud Scheduler (déclencheur quotidien du batch de scoring) | ✅ explicite |
| 11 | `roles/logging.configWriter` | Créer les log sinks qui routent les logs vers le bucket d'archive | ❌ **manquant** |
| 12 | `roles/monitoring.admin` | Créer les alert policies (supervision du service et alertes d'incidents) | ❌ **manquant** |
| 13 | `roles/compute.networkUser` sur **subnet** du host | Consommer le subnet partagé du Shared VPC (Manitou n'autorise pas VPC dédié dans service project) | ❌ **manquant** |

**Demandes à l'admin pour prod : 8**
1. `roles/serviceusage.serviceUsageAdmin`
2. `roles/compute.networkAdmin`
3. `roles/compute.securityAdmin`
4. `roles/vpcaccess.admin`
5. `roles/run.admin`
6. `roles/logging.configWriter`
7. `roles/monitoring.admin`
8. Partage d'un subnet du host (`man-host-project-prod-0cdde83e`) + `roles/compute.networkUser` dessus

---

## SECTION B — Application (runtime + CI/CD)

### B.1 Non-prod `man-prj-sri-np`

#### SA `sa-man-np-ado-devops` — CI/CD Azure DevOps

| Rôle | Pourquoi | Statut |
|---|---|---|
| `roles/artifactregistry.writer` | Pousser les images Docker depuis le pipeline Azure DevOps | ✅ accordé |
| `roles/run.admin` | Déployer les révisions Cloud Run depuis Azure DevOps | ✅ accordé |
| `roles/iam.serviceAccountUser` | Impersonner `sa-man-np-run-ops` pendant le déploiement | ✅ accordé |
| `roles/editor` (bonus) | Rôle large ajouté par l'admin (couvre tout le reste) | ✅ accordé |

**Manquants : 0**

#### SA `sa-man-np-run-ops` — Runtime Cloud Run

| Rôle | Pourquoi | Statut |
|---|---|---|
| `roles/cloudsql.client` | Se connecter à Cloud SQL Postgres | ✅ accordé |
| `roles/aiplatform.user` | Appeler Gemini via Vertex AI | ✅ accordé |
| `roles/logging.logWriter` | Écrire les logs applicatifs | ✅ accordé |
| `roles/secretmanager.secretAccessor` | Lire les secrets au runtime | ✅ accordé |
| `roles/storage.objectAdmin` | Read/write dans les buckets GCS | ✅ accordé |
| `roles/run.invoker` | Permettre à Cloud Scheduler de déclencher l'app | ✅ accordé |
| `roles/bigquery.dataEditor` | Créer/remplir les tables BigQuery pour l'export BI | ❌ **manquant** |
| `roles/bigquery.user` | Soumettre les jobs de chargement BigQuery | ❌ **manquant** |

**Manquants : 2** → `bigquery.dataEditor`, `bigquery.user`

---

### B.2 Prod `man-prj-sri-p`

#### SA `sa-man-p-ado-devops` — CI/CD Azure DevOps

| Rôle | Pourquoi | Statut |
|---|---|---|
| `roles/artifactregistry.writer` | Pousser les images Docker depuis le pipeline Azure DevOps | ❌ **manquant** |
| `roles/run.admin` | Déployer les révisions Cloud Run depuis Azure DevOps | ❌ **manquant** |
| `roles/iam.serviceAccountUser` | Impersonner `sa-man-p-run-ops` pendant le déploiement | ❌ **manquant** |

**Manquants : 3** (SA créé mais aucun rôle accordé)

#### SA `sa-man-p-run-ops` — Runtime Cloud Run

| Rôle | Pourquoi | Statut |
|---|---|---|
| `roles/cloudsql.client` | Se connecter à Cloud SQL Postgres | ✅ accordé |
| `roles/aiplatform.user` | Appeler Gemini via Vertex AI | ✅ accordé |
| `roles/logging.logWriter` | Écrire les logs applicatifs | ✅ accordé |
| `roles/secretmanager.secretAccessor` | Lire les secrets au runtime | ✅ accordé |
| `roles/storage.objectAdmin` | Read/write dans les buckets GCS | ✅ accordé |
| `roles/run.invoker` | Permettre à Cloud Scheduler de déclencher l'app | ✅ accordé |
| `roles/bigquery.dataEditor` | Créer/remplir les tables BigQuery pour l'export BI | ❌ **manquant** |
| `roles/bigquery.user` | Soumettre les jobs de chargement BigQuery | ❌ **manquant** |

**Manquants : 2** → `bigquery.dataEditor`, `bigquery.user`

---

## SECTION C — Récapitulatifs

### C.1 Récap Application — par SA et env

| SA | Env | Manquants |
|---|---|---|
| `sa-man-np-ado-devops` | NP | **0** |
| `sa-man-np-run-ops` | NP | **2** → `bigquery.dataEditor`, `bigquery.user` |
| `sa-man-p-ado-devops` | PROD | **3** → `artifactregistry.writer`, `run.admin`, `iam.serviceAccountUser` |
| `sa-man-p-run-ops` | PROD | **2** → `bigquery.dataEditor`, `bigquery.user` |

**Total : 7 bindings manquants** (2 sur NP, 5 sur PROD).

### C.2 Récap global infra + app

| Périmètre | Manquants NP | Manquants PROD |
|---|---|---|
| Déploiement infra (Terraform) | 2 | 8 |
| CI/CD app (ado-devops) | 0 | 3 |
| Runtime app (run-ops) | 2 | 2 |
| **Total** | **4** | **13** |
