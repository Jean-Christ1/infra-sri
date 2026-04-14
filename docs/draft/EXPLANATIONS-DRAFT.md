# Brouillon — Explications détaillées

> Draft / document de travail. Explications complètes des mécanismes IAM, SAs, auth, password flow pour le projet infra-sri + application SRI.

---

## 1. Les deux Service Accounts mis en place par l'admin

L'admin a créé 2 SAs par environnement :

| SA | Rôle |
|---|---|
| `sa-man-{env}-ado-devops` | **Celui qui exécute** le pipeline (infra + app) |
| `sa-man-{env}-run-ops` | **Celui qui fait tourner** l'app Cloud Run une fois déployée |

Où `{env}` = `np` (non-prod) ou `p` (prod).

---

## 2. Impersonation — c'est quoi ?

**Impersonner** = prendre l'identité de quelqu'un d'autre pour agir à sa place.

**Exemple :** le SA CI/CD doit dire "je déploie ce service qui tournera avec l'identité du SA runtime". Pour faire ça, il doit avoir le droit d'emprunter cette identité. Ce droit s'appelle `iam.serviceAccountUser`.

### Dans notre cas précis

Quand le pipeline Azure DevOps déploie une nouvelle révision Cloud Run, il utilise le SA `sa-ado-devops`. Mais la commande `gcloud run deploy` doit dire à GCP : *"ce service Cloud Run doit tourner avec l'identité `sa-run-ops`"*.

Pour pouvoir **attacher ce runtime SA au service Cloud Run**, le SA CI/CD doit avoir le droit d'**impersonner** le SA runtime. C'est ce que fait `roles/iam.serviceAccountUser`.

### Schéma

```
Pipeline Azure DevOps
       │
       ▼
sa-ado-devops (identité CI/CD)
       │
       │  "deploy Cloud Run avec runtime = sa-run-ops"
       │
       ▼  ← ici il faut le droit "serviceAccountUser"
sa-run-ops (runtime attaché au service déployé)
       │
       ▼
Cloud Run service (tourne avec l'identité run-ops)
```

### Sans ce droit

Le déploiement échoue avec :
```
ERROR: Permission 'iam.serviceaccounts.actAs' denied on
service account sa-run-ops@...
```

---

## 3. Comment les 2 SAs fonctionnent concrètement

### Côté déploiement de l'infra (Terraform)

C'est `sa-ado-devops` qui exécute Terraform depuis Azure DevOps.

Il crée : VPC (ou consomme le Shared VPC), Cloud SQL, buckets GCS, Secret Manager, Artifact Registry, service Cloud Run, Cloud Scheduler.

Il a les droits pour tout faire via `roles/editor` + rôles explicites.

### Côté déploiement de l'application

C'est aussi `sa-ado-devops` qui exécute le pipeline d'app.

3 étapes :

1. **Build** de l'image Docker de l'app
2. **Push** vers Artifact Registry → utilise `artifactregistry.writer`
3. **Deploy** de la nouvelle révision Cloud Run → utilise `run.admin`, en disant : *"ce service tournera sous l'identité `sa-run-ops`"* → nécessite `iam.serviceAccountUser` sur le run-ops

### Runtime (après déploiement)

L'app tourne sous `sa-run-ops`.

Ce SA appelle : Cloud SQL, Vertex AI (Gemini), Secret Manager, GCS, BigQuery.

### Schéma global

```
Azure DevOps pipeline
        │
        ▼
sa-ado-devops  ──► crée l'infra (Terraform)
                ──► build + push image
                ──► deploy Cloud Run avec l'identité run-ops
                              │
                              ▼
                     sa-run-ops (runtime de l'app)
                              │
                              ▼
                     Cloud SQL, Vertex AI, GCS, BQ...
```

---

## 4. Authentification — comment ça marche sans clé dans le code

**Aucune clé n'est embarquée dans le code.**

### Côté CI/CD (Azure DevOps → `sa-ado-devops`)

L'admin a déjà configuré le **Workload Identity Federation** entre Azure DevOps et GCP :

- Le pipeline Azure DevOps s'authentifie auprès de GCP via un **jeton OIDC de courte durée** (pas de clé JSON stockée nulle part)
- Dans la pipeline YAML, une tâche `gcloud` ou `GoogleCloudSdkTool@1` consomme cette fédération
- Le SA `sa-ado-devops` est automatiquement utilisé pour toutes les commandes (`terraform apply`, `docker push`, `gcloud run deploy`)

**Rien à faire côté code** — c'est la ligne de fédération qui fait le lien.

### Côté Runtime (Cloud Run → `sa-run-ops`)

Dans le code Terraform (`modules/compute/main.tf`), on attache le SA au service Cloud Run avec **une simple ligne** :

```hcl
resource "google_cloud_run_v2_service" "api" {
  template {
    service_account = "sa-man-np-run-ops@man-prj-sri-np.iam.gserviceaccount.com"
  }
}
```

Quand le conteneur tourne, les SDK Google (BigQuery, Vertex AI, Cloud SQL, etc.) détectent automatiquement l'identité via **Application Default Credentials (ADC)** — zéro code d'auth à écrire dans l'app Python.

### Résumé très court

| Endroit | Comment |
|---|---|
| Pipeline Azure DevOps | Fédération OIDC (config admin, pas de clé) |
| Code Terraform | On écrit juste l'**email** du SA runtime |
| Code Python de l'app | Rien — ADC automatique via Cloud Run |

**Aucune clé, aucun secret SA dans le code ni dans le repo.**

---

## 5. Attachement du SA runtime à Cloud Run — manuel, pas automatique

Il faut l'écrire explicitement dans le code Terraform. C'est déjà fait dans `modules/compute/main.tf:14` :

```hcl
template {
  service_account = var.service_account_email   # ← "sa-man-np-run-ops@..."
}
```

Si on ne met pas cette ligne, Cloud Run utilise le **SA par défaut Compute Engine** (beaucoup trop de droits, pas conforme au principe de moindre privilège). Donc **obligatoire** de l'écrire.

---

## 6. Password PostgreSQL — où il est stocké, comment l'app le récupère

### Étape 1 — Génération

Terraform génère un mot de passe aléatoire au `terraform apply` :

```hcl
resource "random_password" "db" {
  length = 32
}
```

### Étape 2 — Création de la base avec ce password

`modules/database/main.tf:73` :

```hcl
resource "google_sql_user" "app" {
  password = var.db_password   # ← random_password.db.result
}
```

### Étape 3 — Stockage dans Secret Manager

Terraform pousse le même password dans un secret :

```hcl
resource "google_secret_manager_secret_version" "db_password" {
  secret      = "sri-{env}-secret-db-password"
  secret_data = random_password.db.result
}
```

### Étape 4 — Cloud Run monte le secret comme variable d'env

```hcl
env {
  name = "DB_PASSWORD"
  value_source {
    secret_key_ref {
      secret  = "sri-{env}-secret-db-password"
      version = "latest"
    }
  }
}
```

GCP récupère le secret **à chaque démarrage du conteneur** et l'injecte comme variable d'environnement.

### Étape 5 — L'app Python lit juste une env var

Dans `src/sri/config/settings.py` :

```python
DB_PASSWORD = os.getenv("DB_PASSWORD")
```

L'app **ne voit jamais Secret Manager**, elle voit juste une variable d'env. Pas de SDK, pas de clé, pas d'appel réseau.

### Flux complet

```
random_password (Terraform, en mémoire)
        │
        ├─► google_sql_user.password  (user créé dans Cloud SQL)
        │
        └─► google_secret_manager_secret_version  (stocké dans Secret Manager)
                    │
                    ▼
        Cloud Run env var DB_PASSWORD  (injecté au démarrage)
                    │
                    ▼
        os.getenv("DB_PASSWORD")  (lu par l'app Python)
```

### Points clés

| Point | Détail |
|---|---|
| Le password n'est **jamais écrit** dans le code | OK |
| Le password n'est **jamais commité** dans git | OK |
| Le password est dans le **state Terraform** (GCS chiffré) | C'est pour ça que le state bucket est protégé |
| Rotation | Relancer `terraform apply` regénère + pousse le nouveau secret |
| Droit runtime nécessaire | `roles/secretmanager.secretAccessor` sur le secret → déjà accordé à `sa-run-ops` |

---

## 7. VPC — clarifications (VPN ≠ VPC ≠ VPC Access Connector)

Le code n'utilise **aucun VPN** (pas de `google_compute_vpn_gateway`, `google_compute_vpn_tunnel`, `google_compute_router`). Ce qu'on utilise :

| Ressource dans le code | C'est quoi ? | Rôle nécessaire |
|---|---|---|
| `google_compute_network` (VPC) | Réseau privé virtuel GCP | `roles/compute.networkAdmin` |
| `google_compute_subnetwork` | Sous-réseau dans le VPC | `roles/compute.networkAdmin` |
| `google_vpc_access_connector` | **Serverless VPC Access Connector** — permet à Cloud Run d'atteindre l'IP privée de Cloud SQL | `roles/vpcaccess.admin` |
| `google_compute_firewall` (×2) | Règles firewall | `roles/compute.securityAdmin` |

Le **VPC Access Connector** est souvent confondu avec un VPN à cause du mot "access", mais c'est juste un pont interne GCP entre Cloud Run et ton VPC. Aucune connexion vers l'extérieur de GCP.

### Est-ce qu'un VPN serait nécessaire ?

Non — un Cloud VPN ne serait utile que si :
- L'app devait se connecter à un système **on-prem Manitou** (AD, SAP, DB interne)
- Ou à un autre cloud (AWS/Azure) en privé

Pour SRI : tout est dans GCP (Cloud Run + Cloud SQL + Vertex AI + GCS + BigQuery), **pas besoin de VPN**.

---

## 8. Shared VPC — modèle Manitou

L'admin a mis en place une architecture **Shared VPC** :

| Environnement | Service Project | Host Project |
|---|---|---|
| Non-prod | `man-prj-sri-np` | `man-host-project-non--3e952e05` |
| Prod | `man-prj-sri-p` | `man-host-project-prod-0cdde83e` |

Dans ce modèle :
- Le VPC est dans le **host project** (géré par l'admin Manitou)
- Les ressources applicatives (Cloud Run, Cloud SQL) sont dans le **service project**
- Le service project **consomme** les subnets du host via `roles/compute.networkUser`

### Impact sur le code Terraform

Le code actuel a `create_vpc = true` par défaut — il essaie de **créer un VPC dans le service project**. **Incompatible avec Shared VPC**. Il faut :

1. Passer `create_vpc = false` dans chaque environnement
2. Renseigner `existing_vpc_name` + `existing_vpc_self_link` pointant vers le host
3. Demander à l'admin de **partager un subnet** au service project
4. Obtenir `roles/compute.networkUser` sur ce subnet

---

## 9. Questions ouvertes à poser à l'admin Manitou

1. Quel est le **nom du VPC** partagé (dans `man-host-project-non--3e952e05` et `man-host-project-prod-0cdde83e`) ?
2. Quel **subnet** on doit utiliser (nom + région + CIDR) ?
3. Est-ce que **Private Services Access** est déjà configuré pour Cloud SQL sur ce VPC ? (Obligatoire pour Cloud SQL IP privée)
4. Peut-il accorder `roles/compute.networkUser` à nos SAs sur le subnet ciblé ?
5. Faut-il réserver un `/28` dédié pour le **VPC Access Connector** (Cloud Run → VPC) ou il y en a déjà un ?
