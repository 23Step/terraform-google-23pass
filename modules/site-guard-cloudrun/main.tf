locals {
  auth_origin       = trimsuffix(trimspace(var.pass23_auth_origin), "/")
  secret_id         = var.existing_secret_id != null ? var.existing_secret_id : google_secret_manager_secret.pass23[0].secret_id
  secret_name       = var.existing_secret_id != null ? "projects/${var.project_id}/secrets/${var.existing_secret_id}" : google_secret_manager_secret.pass23[0].name
  effective_ingress = coalesce(var.ingress, var.deployment_mode == "sidecar_proxy" ? "INGRESS_TRAFFIC_ALL" : "INGRESS_TRAFFIC_INTERNAL_ONLY")

  authd_env_map = merge(
    {
      PASS23_SITE_KEY             = var.pass23_site_key
      PASS23_AUTH_ORIGIN          = local.auth_origin
      PASS23_TRUSTED_GEO_PROVIDER = var.trusted_geo_provider
      PASS23_PROXY_TYPE           = var.proxy_type
      PASS23_PROXY_MODE           = var.proxy_mode
      PASS23_LOCK_PROXY_MODE      = "true"
      PASS23_TRUSTED_PROXY_HOPS   = tostring(var.trusted_proxy_hops)
    },
    var.deployment_mode == "sidecar_proxy" ? {
      PORT = tostring(var.authd_port)
    } : {},
    var.extra_env_vars,
  )
}

resource "google_service_account" "site_guard" {
  project      = var.project_id
  account_id   = var.service_account_id
  display_name = "23Pass Site Guard (${var.service_name})"
  description  = "Least-privilege runtime service account for 23Pass Site Guard on Cloud Run."
}

resource "google_secret_manager_secret" "pass23" {
  count = var.existing_secret_id == null ? 1 : 0

  project   = var.project_id
  secret_id = coalesce(var.secret_id, "${var.service_name}-secret-key")
  labels    = var.labels

  replication {
    user_managed {
      replicas {
        location = var.secret_replication_location
      }
    }
  }
}

resource "google_secret_manager_secret_version" "pass23" {
  count = var.existing_secret_id == null && var.pass23_secret_key != null ? 1 : 0

  secret      = google_secret_manager_secret.pass23[0].id
  secret_data = var.pass23_secret_key
}

resource "google_secret_manager_secret_iam_member" "pass23_accessor" {
  project   = var.project_id
  secret_id = local.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.site_guard.email}"
}

resource "google_cloud_run_v2_service" "site_guard" {
  project             = var.project_id
  name                = var.service_name
  location            = var.region
  ingress             = local.effective_ingress
  deletion_protection = var.deletion_protection
  labels              = var.labels

  template {
    service_account = google_service_account.site_guard.email

    scaling {
      min_instance_count = var.min_instance_count
      max_instance_count = var.max_instance_count
    }

    dynamic "containers" {
      for_each = var.deployment_mode == "sidecar_proxy" ? [1] : []
      content {
        name       = var.proxy_container_name
        image      = coalesce(var.proxy_image, "nginx:1.27-alpine")
        depends_on = ["pass23-authd"]

        ports {
          container_port = var.proxy_port
        }

        dynamic "env" {
          for_each = var.proxy_env_vars
          content {
            name  = env.key
            value = env.value
          }
        }

        resources {
          limits = {
            cpu    = var.proxy_cpu
            memory = var.proxy_memory
          }
          cpu_idle          = var.cpu_idle
          startup_cpu_boost = true
        }
      }
    }

    containers {
      name  = "pass23-authd"
      image = var.authd_image

      dynamic "ports" {
        for_each = var.deployment_mode == "authd_only" ? [1] : []
        content {
          container_port = var.authd_port
        }
      }

      dynamic "env" {
        for_each = local.authd_env_map
        content {
          name  = env.key
          value = env.value
        }
      }

      env {
        name = "PASS23_SECRET_KEY"
        value_source {
          secret_key_ref {
            secret  = local.secret_id
            version = var.secret_version
          }
        }
      }

      startup_probe {
        initial_delay_seconds = 2
        period_seconds        = 5
        timeout_seconds       = 3
        failure_threshold     = 6

        http_get {
          path = "/readyz"
          port = var.authd_port
        }
      }

      liveness_probe {
        initial_delay_seconds = 10
        period_seconds        = 15
        timeout_seconds       = 3
        failure_threshold     = 3

        http_get {
          path = "/healthz"
          port = var.authd_port
        }
      }

      resources {
        limits = {
          cpu    = var.authd_cpu
          memory = var.authd_memory
        }
        cpu_idle          = var.cpu_idle
        startup_cpu_boost = true
      }
    }
  }

  depends_on = [
    google_secret_manager_secret_iam_member.pass23_accessor,
    google_secret_manager_secret_version.pass23,
  ]

  lifecycle {
    precondition {
      condition     = var.deployment_mode != "sidecar_proxy" ? true : (var.proxy_image != null ? length(trimspace(var.proxy_image)) > 0 : false)
      error_message = "proxy_image must be provided when deployment_mode = \"sidecar_proxy\"."
    }
  }
}

resource "google_cloud_run_v2_service_iam_member" "public_invoker" {
  count = var.allow_unauthenticated ? 1 : 0

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.site_guard.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
