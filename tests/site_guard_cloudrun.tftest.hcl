mock_provider "google" {}

variables {
  project_id      = "acme-prod-au"
  service_name    = "acme-site-guard"
  pass23_site_key = "pk_test_gcp_cloudrun"
}

run "site_guard_cloudrun_authd_only_defaults" {
  command = apply

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    pass23_secret_key = "sk_test_gcp_cloudrun_secret"
  }

  assert {
    condition     = google_cloud_run_v2_service.site_guard.location == "australia-southeast1"
    error_message = "Cloud Run v2 service must default to australia-southeast1 (Sydney)."
  }

  assert {
    condition     = google_secret_manager_secret.pass23[0].replication[0].user_managed[0].replicas[0].location == "australia-southeast1"
    error_message = "Secret Manager user_managed replication must default to australia-southeast1 (Sydney)."
  }

  assert {
    condition     = google_cloud_run_v2_service.site_guard.ingress == "INGRESS_TRAFFIC_INTERNAL_ONLY"
    error_message = "authd_only mode must default ingress to INGRESS_TRAFFIC_INTERNAL_ONLY."
  }

  assert {
    condition     = length(google_cloud_run_v2_service_iam_member.public_invoker) == 0
    error_message = "allow_unauthenticated must default to false (no allUsers invoker)."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.pass23_accessor.role == "roles/secretmanager.secretAccessor"
    error_message = "Service account IAM binding must grant roles/secretmanager.secretAccessor."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.pass23_accessor.secret_id == output.secret_id
    error_message = "Secret Manager IAM binding must be resource-scoped to the single 23Pass secret."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.pass23_accessor.member == "serviceAccount:${google_service_account.site_guard.email}"
    error_message = "Secret Manager IAM binding must apply only to the dedicated service account."
  }

  assert {
    condition     = length(google_cloud_run_v2_service.site_guard.template[0].containers) == 1
    error_message = "authd_only mode must deploy exactly 1 container."
  }

  assert {
    condition = anytrue([
      for e in google_cloud_run_v2_service.site_guard.template[0].containers[0].env :
      e.name == "PASS23_TRUSTED_GEO_PROVIDER" && e.value == "gcp"
    ])
    error_message = "PASS23_TRUSTED_GEO_PROVIDER must default to gcp."
  }

  assert {
    condition = anytrue([
      for e in google_cloud_run_v2_service.site_guard.template[0].containers[0].env :
      e.name == "PASS23_LOCK_PROXY_MODE" && e.value == "true"
    ])
    error_message = "PASS23_LOCK_PROXY_MODE must be locked to true."
  }

  assert {
    condition = anytrue([
      for e in google_cloud_run_v2_service.site_guard.template[0].containers[0].env :
      length(e.value_source) == 1 &&
      try(e.value_source[0].secret_key_ref[0].secret == output.secret_id, false) &&
      (e.value == null || e.value == "")
      if e.name == "PASS23_SECRET_KEY"
    ])
    error_message = "PASS23_SECRET_KEY must be mounted strictly via Secret Manager secret_key_ref, never plaintext value."
  }

  assert {
    condition     = google_cloud_run_v2_service.site_guard.template[0].containers[0].ports[0].container_port == 2323
    error_message = "authd_only mode must expose container_port 2323 on pass23-authd."
  }
}

run "site_guard_cloudrun_sidecar_proxy_mode" {
  command = apply

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    deployment_mode       = "sidecar_proxy"
    proxy_image           = "australia-southeast1-docker.pkg.dev/acme-prod-au/apps/nginx-proxy:1.0.0"
    proxy_port            = 8080
    existing_secret_id    = "existing-pass23-secret"
    allow_unauthenticated = true
  }

  assert {
    condition     = length(google_secret_manager_secret.pass23) == 0 && output.secret_id == "existing-pass23-secret"
    error_message = "BYO existing_secret_id must skip creating a managed Secret Manager secret."
  }

  assert {
    condition     = google_cloud_run_v2_service.site_guard.ingress == "INGRESS_TRAFFIC_ALL"
    error_message = "sidecar_proxy mode must default ingress to INGRESS_TRAFFIC_ALL."
  }

  assert {
    condition     = length(google_cloud_run_v2_service.site_guard.template[0].containers) == 2
    error_message = "sidecar_proxy mode must deploy 2 containers (reverse proxy + pass23-authd)."
  }

  assert {
    condition     = google_cloud_run_v2_service.site_guard.template[0].containers[0].name == "reverse-proxy" && contains(google_cloud_run_v2_service.site_guard.template[0].containers[0].depends_on, "pass23-authd") && length(google_cloud_run_v2_service.site_guard.template[0].containers[0].depends_on) == 1
    error_message = "Ingress reverse-proxy container must specify depends_on = [\"pass23-authd\"]."
  }

  assert {
    condition     = length(google_cloud_run_v2_service.site_guard.template[0].containers[0].ports) == 1 && google_cloud_run_v2_service.site_guard.template[0].containers[0].ports[0].container_port == 8080
    error_message = "Only the ingress reverse-proxy container must expose container_port 8080."
  }

  assert {
    condition     = google_cloud_run_v2_service.site_guard.template[0].containers[1].name == "pass23-authd" && length(google_cloud_run_v2_service.site_guard.template[0].containers[1].ports) == 0
    error_message = "pass23-authd sidecar must omit ports in sidecar_proxy mode (Cloud Run v2 single ingress port rule)."
  }

  assert {
    condition = anytrue([
      for e in google_cloud_run_v2_service.site_guard.template[0].containers[1].env :
      e.name == "PORT" && e.value == "2323"
    ])
    error_message = "pass23-authd sidecar must set PORT = 2323 in sidecar_proxy mode."
  }

  assert {
    condition     = length(google_cloud_run_v2_service_iam_member.public_invoker) == 1 && google_cloud_run_v2_service_iam_member.public_invoker[0].member == "allUsers"
    error_message = "allow_unauthenticated = true must bind roles/run.invoker for allUsers."
  }
}

run "rejects_invalid_deployment_mode" {
  command = plan

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    deployment_mode = "gke"
  }

  expect_failures = [var.deployment_mode]
}

run "rejects_invalid_service_name" {
  command = plan

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    service_name = "Invalid_Service_Name"
  }

  expect_failures = [var.service_name]
}

run "rejects_invalid_service_account_id" {
  command = plan

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    service_account_id = "short"
  }

  expect_failures = [var.service_account_id]
}

run "rejects_http_auth_origin" {
  command = plan

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    pass23_auth_origin = "http://auth.23pass.com"
  }

  expect_failures = [var.pass23_auth_origin]
}

run "rejects_sidecar_proxy_without_proxy_image" {
  command = plan

  module {
    source = "./modules/site-guard-cloudrun"
  }

  variables {
    deployment_mode = "sidecar_proxy"
    proxy_image     = null
  }

  expect_failures = [google_cloud_run_v2_service.site_guard]
}
