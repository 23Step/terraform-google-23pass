variable "project_id" {
  type        = string
  nullable    = false
  description = "Google Cloud Project ID where Cloud Run, Service Account, and Secret Manager resources are provisioned."

  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "project_id must be a non-empty string."
  }
}

variable "region" {
  type        = string
  default     = "australia-southeast1"
  description = "Google Cloud region for Cloud Run v2 (defaults to australia-southeast1 Sydney for Australian data sovereignty)."
}

variable "service_name" {
  type        = string
  default     = "pass23-site-guard"
  description = "Name of the Cloud Run v2 service."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,48}[a-z0-9]$", var.service_name))
    error_message = "service_name must be lowercase alphanumeric with hyphens, starting with a letter (2 to 50 characters)."
  }
}

variable "service_account_id" {
  type        = string
  default     = "pass23-site-guard"
  description = "Account ID (prefix before @<project>.iam.gserviceaccount.com) for the dedicated least-privilege Cloud Run service account."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.service_account_id))
    error_message = "service_account_id must be 6 to 30 lowercase letters, digits, or hyphens starting with a letter."
  }
}

variable "deployment_mode" {
  type        = string
  default     = "authd_only"
  description = "Cloud Run v2 topology: \"authd_only\" (internal 23pass-authd service on port 2323) or \"sidecar_proxy\" (multi-container ingress reverse proxy + 23pass-authd sidecar on 127.0.0.1:2323)."

  validation {
    condition     = contains(["authd_only", "sidecar_proxy"], var.deployment_mode)
    error_message = "deployment_mode must be \"authd_only\" or \"sidecar_proxy\"."
  }
}

variable "ingress" {
  type        = string
  default     = null
  description = "Optional Cloud Run ingress override (\"INGRESS_TRAFFIC_ALL\", \"INGRESS_TRAFFIC_INTERNAL_ONLY\", or \"INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER\"). Defaults to INGRESS_TRAFFIC_INTERNAL_ONLY for authd_only and INGRESS_TRAFFIC_ALL for sidecar_proxy."

  validation {
    condition = var.ingress == null ? true : contains([
      "INGRESS_TRAFFIC_ALL",
      "INGRESS_TRAFFIC_INTERNAL_ONLY",
      "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER",
    ], var.ingress)
    error_message = "ingress must be null or one of INGRESS_TRAFFIC_ALL, INGRESS_TRAFFIC_INTERNAL_ONLY, or INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER."
  }
}

variable "allow_unauthenticated" {
  type        = bool
  default     = false
  description = "Grant roles/run.invoker to allUsers on the Cloud Run service. Defaults to false for safety; set true only for public-facing sidecar_proxy deployments."
}

variable "deletion_protection" {
  type        = bool
  default     = false
  description = "Prevent Terraform from destroying the Cloud Run v2 service. Recommend setting true in production."
}

variable "pass23_site_key" {
  type        = string
  nullable    = false
  description = "23Pass Site Guard public site key (pk_live_... or pk_test_...)."

  validation {
    condition     = length(trimspace(var.pass23_site_key)) > 0
    error_message = "pass23_site_key must be a non-empty string."
  }
}

variable "pass23_secret_key" {
  type        = string
  default     = null
  sensitive   = true
  description = "Optional 23Pass Site Guard secret key (sk_live_...) written to a managed Secret Manager secret version. Omit to use existing_secret_id or populate the secret out-of-band."
}

variable "existing_secret_id" {
  type        = string
  default     = null
  description = "Optional short ID of an existing Secret Manager secret in var.project_id holding PASS23_SECRET_KEY. When null, this module creates a dedicated secret."
}

variable "secret_id" {
  type        = string
  default     = null
  description = "Optional Secret Manager secret ID created when existing_secret_id is null (defaults to <service_name>-secret-key)."
}

variable "secret_version" {
  type        = string
  default     = "latest"
  description = "Secret Manager version referenced by Cloud Run (for example, \"latest\" or a pinned integer version string)."
}

variable "secret_replication_location" {
  type        = string
  default     = "australia-southeast1"
  description = "Google Cloud region for Secret Manager user-managed replication (defaults to australia-southeast1 Sydney for Australian data sovereignty)."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Base origin URL of the 23Pass authentication and policy control plane."

  validation {
    condition     = startswith(trimspace(var.pass23_auth_origin), "https://")
    error_message = "pass23_auth_origin must use HTTPS."
  }
}

variable "authd_image" {
  type        = string
  default     = "ghcr.io/23step/23pass-authd:latest"
  description = "Container image URI for 23pass-authd (pin to an immutable version tag or digest in production)."
}

variable "authd_port" {
  type        = number
  default     = 2323
  description = "TCP listening port for 23pass-authd."
}

variable "trusted_geo_provider" {
  type        = string
  default     = "gcp"
  description = "Trusted geo header provider passed to PASS23_TRUSTED_GEO_PROVIDER (auto, edge, cloudflare, vercel, cloudfront, gcp, or none)."

  validation {
    condition     = contains(["auto", "edge", "cloudflare", "vercel", "cloudfront", "gcp", "none"], var.trusted_geo_provider)
    error_message = "trusted_geo_provider must be one of auto, edge, cloudflare, vercel, cloudfront, gcp, or none."
  }
}

variable "proxy_type" {
  type        = string
  default     = "nginx"
  description = "Reverse proxy flavor passed to PASS23_PROXY_TYPE (auto, nginx, traefik, caddy, or envoy)."

  validation {
    condition     = contains(["auto", "nginx", "traefik", "caddy", "envoy"], var.proxy_type)
    error_message = "proxy_type must be one of auto, nginx, traefik, caddy, or envoy."
  }
}

variable "proxy_mode" {
  type        = string
  default     = "standard"
  description = "Default subrequest mode passed to PASS23_PROXY_MODE (\"standard\" or \"nginx\")."

  validation {
    condition     = contains(["standard", "nginx"], var.proxy_mode)
    error_message = "proxy_mode must be \"standard\" or \"nginx\"."
  }
}

variable "trusted_proxy_hops" {
  type        = number
  default     = 1
  description = "Number of trusted reverse proxy hops appended to X-Forwarded-For (PASS23_TRUSTED_PROXY_HOPS)."
}

variable "extra_env_vars" {
  type        = map(string)
  default     = {}
  description = "Optional extra non-sensitive environment variables passed to the pass23-authd container."
}

variable "authd_cpu" {
  type        = string
  default     = "1"
  description = "CPU limit for the pass23-authd container."
}

variable "authd_memory" {
  type        = string
  default     = "512Mi"
  description = "Memory limit for the pass23-authd container."
}

variable "proxy_container_name" {
  type        = string
  default     = "reverse-proxy"
  description = "Container name for the ingress reverse proxy when deployment_mode = \"sidecar_proxy\"."
}

variable "proxy_image" {
  type        = string
  default     = null
  description = "Container image URI for the ingress reverse proxy (required when deployment_mode = \"sidecar_proxy\")."
}

variable "proxy_port" {
  type        = number
  default     = 8080
  description = "Ingress TCP port exposed by the reverse proxy container when deployment_mode = \"sidecar_proxy\"."
}

variable "proxy_env_vars" {
  type        = map(string)
  default     = {}
  description = "Optional environment variables passed to the reverse proxy container."
}

variable "proxy_cpu" {
  type        = string
  default     = "1"
  description = "CPU limit for the reverse proxy container when deployment_mode = \"sidecar_proxy\"."
}

variable "proxy_memory" {
  type        = string
  default     = "512Mi"
  description = "Memory limit for the reverse proxy container when deployment_mode = \"sidecar_proxy\"."
}

variable "min_instance_count" {
  type        = number
  default     = 0
  description = "Minimum Cloud Run instance count (set >= 1 in production to eliminate cold starts)."
}

variable "max_instance_count" {
  type        = number
  default     = 10
  description = "Maximum Cloud Run instance count."
}

variable "cpu_idle" {
  type        = bool
  default     = true
  description = "Throttle container CPU when idle between requests."
}

variable "labels" {
  type        = map(string)
  default     = {}
  description = "Labels applied to the Cloud Run service and managed Secret Manager secret."
}
