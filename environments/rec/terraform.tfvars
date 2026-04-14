# -----------------------------------------------------------------------------
# Variable values for the rec environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

project_id   = "man-prj-sri-np"
region       = "europe-west1"
environment  = "rec"
organization = "man"
project_name = "sri"
team         = "supply-chain"
owner        = "b-prigent"

# SAs (admin-provisioned)
runtime_sa_email = "sa-man-np-run-ops@man-prj-sri-np.iam.gserviceaccount.com"
cicd_sa_email    = "sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com"

# Shared VPC (non-prod host project) — exact names to confirm with admin
shared_vpc_host_project_id = "man-host-project-non--3e952e05"
shared_vpc_name            = "REPLACE_WITH_SHARED_VPC_NAME"
shared_subnet_name         = "REPLACE_WITH_SHARED_SUBNET_NAME"
connector_cidr             = "10.8.1.0/28"
