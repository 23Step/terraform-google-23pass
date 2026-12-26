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
  region  = var.region
}

variable "gcp_project_id" {
  type        = string
  description = "Target Google Cloud Project ID."
}

variable "region" {
  type        = string
  default     = "australia-southeast1"
  description = "Google Cloud region (defaults to Sydney)."
}

variable "pass23_site_key" {
  type        = string
  description = "23Pass Site Guard public site key (pk_live_...)."
}

variable "existing_secret_id" {
  type        = string
  description = "Short ID of an existing Secret Manager secret containing PASS23_SECRET_KEY."
}

module "site_guard_cloudrun" {
  source = "../../modules/site-guard-cloudrun"

  project_id         = var.gcp_project_id
  region             = var.region
  service_name       = "pass23-site-guard"
  deployment_mode    = "authd_only"
  pass23_site_key    = var.pass23_site_key
  existing_secret_id = var.existing_secret_id
}

output "service_uri" {
  description = "Internal Cloud Run v2 URI for 23pass-authd."
  value       = module.site_guard_cloudrun.service_uri
}

output "service_account_email" {
  description = "Dedicated least-privilege Cloud Run service account."
  value       = module.site_guard_cloudrun.service_account_email
}
