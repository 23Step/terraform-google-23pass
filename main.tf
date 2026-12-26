module "site_guard_cloudrun" {
  source = "./modules/site-guard-cloudrun"
  count  = var.enable_site_guard_cloudrun ? 1 : 0

  project_id                  = var.project_id
  region                      = var.region
  service_name                = var.cloudrun_service_name
  service_account_id          = var.cloudrun_service_account_id
  deployment_mode             = var.cloudrun_deployment_mode
  ingress                     = var.cloudrun_ingress
  allow_unauthenticated       = var.cloudrun_allow_unauthenticated
  deletion_protection         = var.cloudrun_deletion_protection
  pass23_site_key             = var.cloudrun_pass23_site_key
  pass23_secret_key           = var.cloudrun_pass23_secret_key
  existing_secret_id          = var.cloudrun_existing_secret_id
  secret_id                   = var.cloudrun_secret_id
  secret_version              = var.cloudrun_secret_version
  secret_replication_location = var.cloudrun_secret_replication_location
  pass23_auth_origin          = var.pass23_auth_origin
  authd_image                 = var.cloudrun_authd_image
  authd_port                  = var.cloudrun_authd_port
  trusted_geo_provider        = var.cloudrun_trusted_geo_provider
  proxy_type                  = var.cloudrun_proxy_type
  proxy_mode                  = var.cloudrun_proxy_mode
  trusted_proxy_hops          = var.cloudrun_trusted_proxy_hops
  extra_env_vars              = var.cloudrun_extra_env_vars
  authd_cpu                   = var.cloudrun_authd_cpu
  authd_memory                = var.cloudrun_authd_memory
  proxy_container_name        = var.cloudrun_proxy_container_name
  proxy_image                 = var.cloudrun_proxy_image
  proxy_port                  = var.cloudrun_proxy_port
  proxy_env_vars              = var.cloudrun_proxy_env_vars
  proxy_cpu                   = var.cloudrun_proxy_cpu
  proxy_memory                = var.cloudrun_proxy_memory
  min_instance_count          = var.cloudrun_min_instance_count
  max_instance_count          = var.cloudrun_max_instance_count
  cpu_idle                    = var.cloudrun_cpu_idle
  labels                      = var.labels
}

module "identity_platform_oidc" {
  source = "./modules/identity-platform-oidc"
  count  = var.enable_identity_platform_oidc ? 1 : 0

  project_id                = var.project_id
  provider_id_suffix        = var.idp_provider_id_suffix
  display_name              = var.idp_display_name
  enabled                   = var.idp_enabled
  pass23_auth_origin        = var.pass23_auth_origin
  pass23_oidc_client_id     = var.idp_pass23_oidc_client_id
  pass23_oidc_client_secret = var.idp_pass23_oidc_client_secret
}
