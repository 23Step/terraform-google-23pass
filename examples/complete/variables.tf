variable "gcp_project_id" {
  type        = string
  description = "Target Google Cloud / Firebase Project ID."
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
  description = "Short ID of an existing Secret Manager secret storing PASS23_SECRET_KEY."
}

variable "proxy_image" {
  type        = string
  description = "Customer NGINX/Envoy reverse-proxy image forwarding auth subrequests to 127.0.0.1:2323."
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
