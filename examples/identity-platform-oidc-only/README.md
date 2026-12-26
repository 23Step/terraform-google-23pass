# Google Cloud Identity Platform / Firebase Auth OIDC Only Example

Minimal configuration registering **23Pass** (`oidc.23pass`) in **Google Cloud Identity Platform / Firebase Auth**.

```bash
terraform init
terraform apply \
  -var="gcp_project_id=acme-au-prod" \
  -var="pass23_oidc_client_id=<CLIENT_ID>" \
  -var="pass23_oidc_client_secret=<CLIENT_SECRET>"
```
