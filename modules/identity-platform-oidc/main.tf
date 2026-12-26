locals {
  auth_origin           = trimsuffix(trimspace(var.pass23_auth_origin), "/")
  firebase_provider_id  = "oidc.${var.provider_id_suffix}"
  firebase_callback_uri = "https://${var.project_id}.firebaseapp.com/__/auth/handler"
}

resource "google_identity_platform_oauth_idp_config" "pass23" {
  project       = var.project_id
  name          = local.firebase_provider_id
  display_name  = var.display_name
  enabled       = var.enabled
  issuer        = local.auth_origin
  client_id     = var.pass23_oidc_client_id
  client_secret = var.pass23_oidc_client_secret

  response_type {
    code = true
  }
}
