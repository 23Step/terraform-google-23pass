terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0, < 8.12.1"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
}

variable "gcp_project_id" {
  type        = string
  description = "Target Google Cloud / Firebase Project ID with Identity Platform enabled."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id."
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}

module "identity_platform_oidc" {
  source = "../../modules/identity-platform-oidc"

  project_id                = var.gcp_project_id
  pass23_oidc_client_id     = var.pass23_oidc_client_id
  pass23_oidc_client_secret = var.pass23_oidc_client_secret
}

output "pass23_setup_summary" {
  description = "Register firebase_callback_uri in 23Pass Dashboard -> Login & OIDC."
  value       = module.identity_platform_oidc.pass23_setup_summary
}
