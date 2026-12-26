mock_provider "google" {}

run "root_disabled_defaults" {
  command = apply

  variables {
    project_id = "acme-prod-au"
  }

  assert {
    condition     = output.site_guard_cloudrun == null
    error_message = "site_guard_cloudrun output must be null when enable_site_guard_cloudrun = false."
  }

  assert {
    condition     = output.identity_platform_oidc == null
    error_message = "identity_platform_oidc output must be null when enable_identity_platform_oidc = false."
  }
}

run "root_both_modules_enabled" {
  command = apply

  variables {
    project_id = "acme-prod-au"

    enable_site_guard_cloudrun = true
    cloudrun_service_name      = "acme-site-guard"
    cloudrun_pass23_site_key   = "pk_test_gcp_root"
    cloudrun_pass23_secret_key = "sk_test_gcp_root"

    enable_identity_platform_oidc = true
    idp_pass23_oidc_client_id     = "pass23_gcp_client_test"
    idp_pass23_oidc_client_secret = "pass23_gcp_secret_test"
  }

  assert {
    condition     = output.site_guard_cloudrun != null
    error_message = "site_guard_cloudrun output must be populated when enable_site_guard_cloudrun = true."
  }

  assert {
    condition     = output.site_guard_cloudrun.region == "australia-southeast1"
    error_message = "Cloud Run region must default to australia-southeast1 (Sydney)."
  }

  assert {
    condition     = output.site_guard_cloudrun.deployment_mode == "authd_only"
    error_message = "Cloud Run deployment_mode must default to authd_only."
  }

  assert {
    condition     = output.identity_platform_oidc != null
    error_message = "identity_platform_oidc output must be populated when enable_identity_platform_oidc = true."
  }

  assert {
    condition     = output.identity_platform_oidc.firebase_provider_id == "oidc.23pass"
    error_message = "Identity Platform provider ID must default to oidc.23pass."
  }

  assert {
    condition     = output.identity_platform_oidc.firebase_callback_uri == "https://acme-prod-au.firebaseapp.com/__/auth/handler"
    error_message = "Firebase callback URI must match project_id."
  }
}
