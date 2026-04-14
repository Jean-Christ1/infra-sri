# -----------------------------------------------------------------------------
# Input variables for the IAM module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "service_account_emails" {
  description = <<EOT
Map of logical SA keys to their FULL email addresses, as provisioned by the
Manitou platform admin. Example:
{
  runtime = "sa-man-np-run-ops@man-prj-sri-np.iam.gserviceaccount.com"
  cicd    = "sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com"
}
EOT
  type        = map(string)
}
