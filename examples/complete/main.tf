module "pass23_gcp" {
  source = "../.."

  project_id = var.gcp_project_id
  region     = var.region

  # 1. Sydney Cloud Run v2 Site Guard (multi-container reverse proxy + 23pass-authd sidecar)
  enable_site_guard_cloudrun  = true
  cloudrun_service_name       = "acme-site-guard"
  cloudrun_service_account_id = "acme-site-guard"
  cloudrun_deployment_mode    = "sidecar_proxy"
  cloudrun_proxy_image        = var.proxy_image
  cloudrun_pass23_site_key    = var.pass23_site_key
  cloudrun_existing_secret_id = var.existing_secret_id
  cloudrun_min_instance_count = 1

  # 2. Google Cloud Identity Platform / Firebase Auth OIDC (3FA Login)
  enable_identity_platform_oidc = true
  idp_pass23_oidc_client_id     = var.pass23_oidc_client_id
  idp_pass23_oidc_client_secret = var.pass23_oidc_client_secret

  labels = {
    managed-by = "terraform"
    suite      = "23pass"
  }
}
