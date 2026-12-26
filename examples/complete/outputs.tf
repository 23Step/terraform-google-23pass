output "site_guard_cloudrun" {
  description = "Sydney Cloud Run v2 service URI, service account, and Secret Manager metadata."
  value       = module.pass23_gcp.site_guard_cloudrun
}

output "identity_platform_oidc" {
  description = "Firebase Auth / Identity Platform OIDC provider ID and callback URI."
  value       = module.pass23_gcp.identity_platform_oidc
}
