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

# Shared VPC (prod host project)
shared_vpc_host_project_id = "man-host-project-prod-0cdde83e"
shared_vpc_name            = "man-spoke-vpc-lz-prod-01"
shared_subnet_name         = "man-spoke-snet-lz-prod-sri-01"
connector_cidr             = "10.9.0.0/28"
