output "service_name" {
  description = "Name of the Cloud Run v2 service."
  value       = google_cloud_run_v2_service.site_guard.name
}

output "service_id" {
  description = "Full resource ID of the Cloud Run v2 service."
  value       = google_cloud_run_v2_service.site_guard.id
}

output "service_uri" {
  description = "HTTPS URI of the deployed Cloud Run v2 service."
  value       = google_cloud_run_v2_service.site_guard.uri
}

output "service_account_email" {
  description = "Email address of the dedicated least-privilege Cloud Run service account."
  value       = google_service_account.site_guard.email
}

output "secret_id" {
  description = "Short Secret Manager secret ID holding PASS23_SECRET_KEY."
  value       = local.secret_id
}

output "secret_name" {
  description = "Full Secret Manager resource name holding PASS23_SECRET_KEY."
  value       = local.secret_name
}

output "deployment_mode" {
  description = "Active Cloud Run deployment mode (authd_only or sidecar_proxy)."
  value       = var.deployment_mode
}

output "region" {
  description = "Google Cloud region where the Cloud Run v2 service is deployed."
  value       = var.region
}
