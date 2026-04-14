# -----------------------------------------------------------------------------
# Variable values for the prd environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

project_id   = "man-prj-sri-p"
region       = "europe-west1"
environment  = "prd"
organization = "man"
project_name = "sri"
team         = "supply-chain"
owner        = "b-prigent"

# SAs (admin-provisioned)
runtime_sa_email = "sa-man-p-run-ops@man-prj-sri-p.iam.gserviceaccount.com"
cicd_sa_email    = "sa-man-p-ado-devops@man-prj-sri-p.iam.gserviceaccount.com"

# Shared VPC (prod host project) — exact names to confirm with admin
shared_vpc_host_project_id = "man-host-project-prod-0cdde83e"
shared_vpc_name            = "REPLACE_WITH_SHARED_VPC_NAME"
shared_subnet_name         = "REPLACE_WITH_SHARED_SUBNET_NAME"
connector_cidr             = "10.9.0.0/28"
