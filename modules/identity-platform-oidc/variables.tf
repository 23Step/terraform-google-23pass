variable "project_id" {
  type        = string
  nullable    = false
  description = "Google Cloud / Firebase Project ID with Identity Platform enabled."

  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "project_id must be a non-empty string."
  }
}

variable "provider_id_suffix" {
  type        = string
  default     = "23pass"
  description = "Suffix appended to \"oidc.\" to form the Firebase Auth / Identity Platform provider ID (defaults to \"23pass\" -> \"oidc.23pass\")."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9._-]{0,62}$", var.provider_id_suffix))
    error_message = "provider_id_suffix must start with a lowercase letter or digit and contain only lowercase letters, digits, dots, underscores, or hyphens."
  }
}

variable "display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name of the 23Pass OIDC provider in Google Cloud Identity Platform / Firebase Auth."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Whether the 23Pass OIDC provider configuration is enabled."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Base OIDC issuer URL of 23Pass."

  validation {
    condition     = startswith(trimspace(var.pass23_auth_origin), "https://")
    error_message = "pass23_auth_origin must use HTTPS."
  }
}

variable "pass23_oidc_client_id" {
  type        = string
  nullable    = false
  description = "23Pass OIDC 3FA Provider client_id."

  validation {
    condition     = length(trimspace(var.pass23_oidc_client_id)) > 0
    error_message = "pass23_oidc_client_id must be a non-empty string."
  }
}

variable "pass23_oidc_client_secret" {
  type        = string
  nullable    = false
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret (required for Authorization Code flow)."

  validation {
    condition     = length(trimspace(var.pass23_oidc_client_secret)) > 0
    error_message = "pass23_oidc_client_secret must be a non-empty string."
  }
}
