# Architecture Overview

## Service Diagram

```
                    +-----------------+
                    | Cloud Scheduler |
                    |  (daily batch)  |
                    +--------+--------+
                             | OIDC Auth
                             v
+----------------+  +--------+--------+  +------------------+
| Artifact       |->|   Cloud Run     |->|   Vertex AI      |
| Registry       |  |  (FastAPI SRI)  |  | (Gemini models)  |
| (Docker images)|  +--+-----------+--+  +------------------+
+----------------+     |           |
                       |           |
            +----------+     +-----+-------+
            v                v             v
    +-------+------+  +-----+-----+  +----+----------+
    | Cloud SQL    |  | Secret    |  | Cloud Storage |
    | PostgreSQL   |  | Manager   |  | (3 buckets)   |
    | (private IP) |  | (6 keys)  |  +---------------+
    +--------------+  +-----------+
            |
    +-------+-------+
    | VPC / Subnet  |
    | VPC Connector |
    +---------------+
```

## Network Topology

All services communicate within the GCP project perimeter:

- **Cloud Run** connects to **Cloud SQL** via **Serverless VPC Access connector** (private IP only)
- **Cloud Run** accesses **Vertex AI**, **Secret Manager**, and **Cloud Storage** via Google internal APIs
- **Cloud Scheduler** invokes **Cloud Run** via authenticated HTTP POST (OIDC token)
- **No public IP** on Cloud SQL — all database traffic stays within the VPC
- Firewall rules restrict ingress to PostgreSQL port 5432 from VPC connector CIDR only

## Data Flow

1. **Cloud Scheduler** triggers the batch endpoint on Cloud Run daily at 02:00 CET
2. **Cloud Run** reads configuration and secrets from **Secret Manager**
3. **Cloud Run** queries external news APIs (egress HTTPS 443)
4. **Cloud Run** calls **Vertex AI Gemini** for risk analysis (Signal Extractor, Cruncher, Explainer agents)
5. **Cloud Run** writes scoring results to **Cloud SQL PostgreSQL**
6. **Cloud Run** stores raw data and artifacts in **Cloud Storage** buckets
7. **Cloud Logging** captures structured JSON logs and archives them to the logs-archive GCS bucket
8. **Cloud Monitoring** watches error rates and CPU utilization, alerting via email

## Environment Isolation

Each environment (dev, rec, prd) uses:
- A dedicated GCP project
- Separate Terraform state in its own GCS bucket
- Identical module structure with environment-specific variable values
- Independent IAM service accounts

## Module Dependency Graph

```
project-apis (1)
├── networking (2) ──────────────────────────┐
├── iam (3)                                  │
│   ├── secrets (4)                          │
│   ├── storage (6)                          │
│   └── registry (7)                         │
├── database (5) ← networking + iam          │
├── compute (8) ← ALL upstream modules ──────┘
│   ├── scheduler (9)
│   └── monitoring (11)
└── logging (10) ← storage
```
