output "site_guard_cloudrun" {
  description = "Outputs from the site-guard-cloudrun submodule (null when enable_site_guard_cloudrun = false)."
  value = var.enable_site_guard_cloudrun ? {
    service_name          = module.site_guard_cloudrun[0].service_name
    service_id            = module.site_guard_cloudrun[0].service_id
    service_uri           = module.site_guard_cloudrun[0].service_uri
    service_account_email = module.site_guard_cloudrun[0].service_account_email
    secret_id             = module.site_guard_cloudrun[0].secret_id
    secret_name           = module.site_guard_cloudrun[0].secret_name
    deployment_mode       = module.site_guard_cloudrun[0].deployment_mode
    region                = module.site_guard_cloudrun[0].region
  } : null
}

output "identity_platform_oidc" {
  description = "Outputs from the identity-platform-oidc submodule (null when enable_identity_platform_oidc = false)."
  value = var.enable_identity_platform_oidc ? {
    idp_config_id         = module.identity_platform_oidc[0].idp_config_id
    firebase_provider_id  = module.identity_platform_oidc[0].firebase_provider_id
    firebase_callback_uri = module.identity_platform_oidc[0].firebase_callback_uri
    pass23_setup_summary  = module.identity_platform_oidc[0].pass23_setup_summary
  } : null
}
