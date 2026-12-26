mock_provider "google" {}

variables {
  project_id                = "acme-prod-au"
  pass23_oidc_client_id     = "pass23_gcp_oidc_client"
  pass23_oidc_client_secret = "pass23_gcp_oidc_secret"
}

run "identity_platform_oidc_defaults" {
  command = apply

  module {
    source = "./modules/identity-platform-oidc"
  }

  assert {
    condition     = google_identity_platform_oauth_idp_config.pass23.name == "oidc.23pass"
    error_message = "Identity Platform OIDC provider name must default to oidc.23pass."
  }

  assert {
    condition     = google_identity_platform_oauth_idp_config.pass23.issuer == "https://auth.23pass.com"
    error_message = "OIDC issuer must default to https://auth.23pass.com."
  }

  assert {
    condition     = google_identity_platform_oauth_idp_config.pass23.response_type[0].code == true
    error_message = "OIDC response_type.code must be true (Authorization Code flow)."
  }

  assert {
    condition     = google_identity_platform_oauth_idp_config.pass23.enabled == true
    error_message = "OIDC provider must be enabled by default."
  }

  assert {
    condition     = output.firebase_provider_id == "oidc.23pass"
    error_message = "firebase_provider_id output must equal oidc.23pass."
  }

  assert {
    condition     = output.firebase_callback_uri == "https://acme-prod-au.firebaseapp.com/__/auth/handler"
    error_message = "firebase_callback_uri output must format project_id correctly."
  }
}

run "rejects_invalid_provider_id_suffix" {
  command = plan

  module {
    source = "./modules/identity-platform-oidc"
  }

  variables {
    provider_id_suffix = "Invalid_Upper"
  }

  expect_failures = [var.provider_id_suffix]
}

run "rejects_http_auth_origin" {
  command = plan

  module {
    source = "./modules/identity-platform-oidc"
  }

  variables {
    pass23_auth_origin = "http://auth.23pass.com"
  }

  expect_failures = [var.pass23_auth_origin]
}

run "rejects_empty_client_secret" {
  command = plan

  module {
    source = "./modules/identity-platform-oidc"
  }

  variables {
    pass23_oidc_client_secret = "   "
  }

  expect_failures = [var.pass23_oidc_client_secret]
}
