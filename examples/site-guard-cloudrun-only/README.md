# Google Cloud Run v2 Site Guard Only Example

Minimal configuration deploying an internal-only **Sydney (`australia-southeast1`) Cloud Run v2 `23pass-authd` service** with a dedicated least-privilege service account and resource-scoped Secret Manager access.

```bash
terraform init
terraform apply \
  -var="gcp_project_id=acme-au-prod" \
  -var="pass23_site_key=pk_live_..." \
  -var="existing_secret_id=pass23-secret-key"
```
