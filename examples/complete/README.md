# Complete Example — Sydney Cloud Run v2 Site Guard + Identity Platform OIDC

Deploys both a **Sydney (`australia-southeast1`) Cloud Run v2 multi-container Site Guard service** (`reverse-proxy` + `23pass-authd` sidecar) and **Google Cloud Identity Platform / Firebase Auth OIDC (`oidc.23pass`)** using the root module.

## Usage

```bash
terraform init
terraform plan \
  -var="gcp_project_id=acme-au-prod" \
  -var="pass23_site_key=pk_live_..." \
  -var="existing_secret_id=pass23-secret-key" \
  -var="proxy_image=australia-southeast1-docker.pkg.dev/acme-au-prod/apps/nginx-proxy:1.0.0" \
  -var="pass23_oidc_client_id=<CLIENT_ID>" \
  -var="pass23_oidc_client_secret=<CLIENT_SECRET>"
```
