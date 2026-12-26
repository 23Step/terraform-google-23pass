# ---------------------------------------------------------------------------
# Feature Toggles & Shared Inputs
# ---------------------------------------------------------------------------

variable "enable_site_guard_cloudrun" {
  type        = bool
  default     = false
  description = "Deploy 23pass-authd as a zero-code Site Guard service or sidecar on Google Cloud Run v2."
}

variable "enable_identity_platform_oidc" {
  type        = bool
  default     = false
  description = "Deploy 23Pass as an OIDC Identity Provider in Google Cloud Identity Platform / Firebase Auth."
}

variable "project_id" {
  type        = string
  description = "Google Cloud Project ID where Cloud Run, Secret Manager, and/or Identity Platform resources are provisioned."
}

variable "region" {
  type        = string
  default     = "australia-southeast1"
  description = "Google Cloud region for Cloud Run v2 (defaults to australia-southeast1 Sydney)."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Base origin URL of the 23Pass authentication and OIDC control plane."
}

variable "labels" {
  type        = map(string)
  default     = {}
  description = "Labels applied to created Google Cloud resources."
}

# ---------------------------------------------------------------------------
# Cloud Run v2 Site Guard Inputs (used when enable_site_guard_cloudrun = true)
# ---------------------------------------------------------------------------

variable "cloudrun_service_name" {
  type        = string
  default     = "pass23-site-guard"
  description = "Cloud Run v2 service name."
}

variable "cloudrun_service_account_id" {
  type        = string
  default     = "pass23-site-guard"
  description = "Account ID for the dedicated least-privilege Cloud Run service account."
}

variable "cloudrun_deployment_mode" {
  type        = string
  default     = "authd_only"
  description = "Cloud Run v2 topology: \"authd_only\" (internal default) or \"sidecar_proxy\" (multi-container proxy + 23pass-authd)."
}

variable "cloudrun_ingress" {
  type        = string
  default     = null
  description = "Optional Cloud Run ingress override (defaults to INGRESS_TRAFFIC_INTERNAL_ONLY for authd_only, INGRESS_TRAFFIC_ALL for sidecar_proxy)."
}

variable "cloudrun_allow_unauthenticated" {
  type        = bool
  default     = false
  description = "Grant roles/run.invoker to allUsers on the Cloud Run service (defaults to false)."
}

variable "cloudrun_deletion_protection" {
  type        = bool
  default     = false
  description = "Prevent Terraform from destroying the Cloud Run v2 service."
}

variable "cloudrun_pass23_site_key" {
  type        = string
  default     = null
  description = "23Pass Site Guard public site key (pk_live_...). Required when enable_site_guard_cloudrun = true."
}

variable "cloudrun_pass23_secret_key" {
  type        = string
  default     = null
  sensitive   = true
  description = "Optional 23Pass Site Guard secret key written to a managed Secret Manager secret version."
}

variable "cloudrun_existing_secret_id" {
  type        = string
  default     = null
  description = "Optional short ID of an existing Secret Manager secret in var.project_id holding PASS23_SECRET_KEY."
}

variable "cloudrun_secret_id" {
  type        = string
  default     = null
  description = "Optional Secret Manager secret ID created when cloudrun_existing_secret_id is null."
}

variable "cloudrun_secret_version" {
  type        = string
  default     = "latest"
  description = "Secret Manager version referenced by Cloud Run."
}

variable "cloudrun_secret_replication_location" {
  type        = string
  default     = "australia-southeast1"
  description = "Google Cloud region for Secret Manager user-managed replication (defaults to australia-southeast1 Sydney)."
}

variable "cloudrun_authd_image" {
  type        = string
  default     = "ghcr.io/23step/23pass-authd:latest"
  description = "Container image URI for 23pass-authd."
}

variable "cloudrun_authd_port" {
  type        = number
  default     = 2323
  description = "TCP listening port for 23pass-authd."
}

variable "cloudrun_trusted_geo_provider" {
  type        = string
  default     = "gcp"
  description = "PASS23_TRUSTED_GEO_PROVIDER setting for 23pass-authd."
}

variable "cloudrun_proxy_type" {
  type        = string
  default     = "nginx"
  description = "PASS23_PROXY_TYPE setting for 23pass-authd."
}

variable "cloudrun_proxy_mode" {
  type        = string
  default     = "standard"
  description = "PASS23_PROXY_MODE setting for 23pass-authd."
}

variable "cloudrun_trusted_proxy_hops" {
  type        = number
  default     = 1
  description = "PASS23_TRUSTED_PROXY_HOPS setting for 23pass-authd."
}

variable "cloudrun_extra_env_vars" {
  type        = map(string)
  default     = {}
  description = "Optional extra environment variables passed to 23pass-authd."
}

variable "cloudrun_authd_cpu" {
  type        = string
  default     = "1"
  description = "CPU limit for the pass23-authd container."
}

variable "cloudrun_authd_memory" {
  type        = string
  default     = "512Mi"
  description = "Memory limit for the pass23-authd container."
}

variable "cloudrun_proxy_container_name" {
  type        = string
  default     = "reverse-proxy"
  description = "Ingress reverse proxy container name when cloudrun_deployment_mode = \"sidecar_proxy\"."
}

variable "cloudrun_proxy_image" {
  type        = string
  default     = null
  description = "Container image URI for the ingress reverse proxy when cloudrun_deployment_mode = \"sidecar_proxy\"."
}

variable "cloudrun_proxy_port" {
  type        = number
  default     = 8080
  description = "Ingress TCP port exposed by the reverse proxy container."
}

variable "cloudrun_proxy_env_vars" {
  type        = map(string)
  default     = {}
  description = "Optional environment variables passed to the reverse proxy container."
}

variable "cloudrun_proxy_cpu" {
  type        = string
  default     = "1"
  description = "CPU limit for the reverse proxy container."
}

variable "cloudrun_proxy_memory" {
  type        = string
  default     = "512Mi"
  description = "Memory limit for the reverse proxy container."
}

variable "cloudrun_min_instance_count" {
  type        = number
  default     = 0
  description = "Minimum Cloud Run instance count."
}

variable "cloudrun_max_instance_count" {
  type        = number
  default     = 10
  description = "Maximum Cloud Run instance count."
}

variable "cloudrun_cpu_idle" {
  type        = bool
  default     = true
  description = "Throttle Cloud Run container CPU when idle."
}

# ---------------------------------------------------------------------------
# Identity Platform / Firebase Auth OIDC Inputs (used when enable_identity_platform_oidc = true)
# ---------------------------------------------------------------------------

variable "idp_provider_id_suffix" {
  type        = string
  default     = "23pass"
  description = "Suffix appended to \"oidc.\" for the Firebase Auth / Identity Platform provider ID."
}

variable "idp_display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name of the 23Pass OIDC provider in Identity Platform."
}

variable "idp_enabled" {
  type        = bool
  default     = true
  description = "Enable the 23Pass OIDC provider configuration."
}

variable "idp_pass23_oidc_client_id" {
  type        = string
  default     = null
  description = "23Pass OIDC 3FA Provider client_id. Required when enable_identity_platform_oidc = true."
}

variable "idp_pass23_oidc_client_secret" {
  type        = string
  default     = null
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret. Required when enable_identity_platform_oidc = true."
}
