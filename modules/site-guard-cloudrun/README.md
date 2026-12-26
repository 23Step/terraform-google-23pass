# Google Cloud Run v2 Site Guard (`23pass-authd`) — Zero-Code Route Guard

Deploys **`ghcr.io/23step/23pass-authd:latest`** on **Google Cloud Run v2** in Sydney (`australia-southeast1`) by default, with a dedicated least-privilege service account and Australian-resident Secret Manager replication.

## What This Module Creates

1. **Dedicated Service Account** (`google_service_account`) with no project-wide IAM roles.
2. **Secret Manager Secret** (`google_secret_manager_secret` with `user_managed` replication in `australia-southeast1` + optional secret version, or reuse `existing_secret_id`) for `PASS23_SECRET_KEY`.
3. **Resource-Scoped Secret Accessor IAM** (`google_secret_manager_secret_iam_member`) granting `roles/secretmanager.secretAccessor` strictly on the single 23Pass secret resource.
4. **Cloud Run v2 Service** (`google_cloud_run_v2_service`) supporting two topologies via `deployment_mode`:
   - **`"authd_only"`** *(default)*: Internal-only service (`INGRESS_TRAFFIC_INTERNAL_ONLY`) exposing `23pass-authd` on port `2323` with `/readyz` startup probe and `/healthz` liveness probe.
   - **`"sidecar_proxy"`**: Multi-container Cloud Run v2 service running your ingress reverse proxy (NGINX, Traefik, Caddy, or Envoy) on `proxy_port` with `depends_on = ["pass23-authd"]`, forwarding auth subrequests to `23pass-authd` on `127.0.0.1:2323`.
5. **Opt-in Public Invoker** (`google_cloud_run_v2_service_iam_member`, `allow_unauthenticated = false` by default).

## Usage

```hcl
module "site_guard_cloudrun" {
  source  = "23Step/23pass/google//modules/site-guard-cloudrun"
  version = "~> 1.0"

  project_id         = var.gcp_project_id
  region             = "australia-southeast1"
  service_name       = "acme-site-guard"
  deployment_mode    = "sidecar_proxy"
  proxy_image        = "australia-southeast1-docker.pkg.dev/${var.gcp_project_id}/apps/nginx-proxy:1.0.0"
  pass23_site_key    = var.pass23_site_key
  existing_secret_id = var.pass23_secret_id
  min_instance_count = 1
}
```
