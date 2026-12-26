output "idp_config_id" {
  description = "Resource ID of the Google Cloud Identity Platform OAuth OIDC provider config."
  value       = google_identity_platform_oauth_idp_config.pass23.id
}

output "firebase_provider_id" {
  description = "Firebase Auth / Identity Platform provider ID (for example, \"oidc.23pass\") passed to OAuthProvider()."
  value       = local.firebase_provider_id
}

output "firebase_callback_uri" {
  description = "Firebase Auth OIDC handler URI to register in 23Pass Dashboard -> Login & OIDC -> Allowed Redirect URIs."
  value       = local.firebase_callback_uri
}

output "pass23_setup_summary" {
  description = "Summary of GCP Identity Platform / Firebase Auth OIDC settings to register in the 23Pass Dashboard."
  value = {
    project_id            = var.project_id
    idp_config_id         = google_identity_platform_oauth_idp_config.pass23.id
    firebase_provider_id  = local.firebase_provider_id
    firebase_callback_uri = local.firebase_callback_uri
    issuer                = local.auth_origin
    response_type         = "code"
    enabled               = var.enabled
  }
}
