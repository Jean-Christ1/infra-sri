# -----------------------------------------------------------------------------
# Outputs for the database module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "instance_name" {
  description = "Name of the Cloud SQL instance"
  value       = google_sql_database_instance.main.name
}

output "instance_connection_name" {
  description = "Connection name for Cloud SQL Auth Proxy"
  value       = google_sql_database_instance.main.connection_name
}

output "private_ip_address" {
  description = "Private IP address of the Cloud SQL instance"
  value       = google_sql_database_instance.main.private_ip_address
}

output "database_name" {
  description = "Name of the application database"
  value       = google_sql_database.app.name
}

output "db_user" {
  description = "Name of the application database user"
  value       = google_sql_user.app.name
}

output "db_password" {
  description = "Randomly generated password for the application database user"
  value       = random_password.db_password.result
  sensitive   = true
}
