# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-google-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-google-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **Australian data sovereignty by default**: `modules/site-guard-cloudrun` defaults both the Cloud Run v2 service and Secret Manager user-managed replication to `australia-southeast1` (Sydney).
- **Resource-scoped least privilege**: The dedicated Cloud Run service account is granted `roles/secretmanager.secretAccessor` exclusively on the single 23Pass Secret Manager secret resource—never at project scope.
- **Internal-only & private-by-default ingress**: `authd_only` mode defaults to `INGRESS_TRAFFIC_INTERNAL_ONLY` and `allow_unauthenticated = false` so `23pass-authd` is never accidentally exposed to the public internet.
- **Secret Manager injection & locked proxy mode**: `PASS23_SECRET_KEY` is mounted strictly via `secret_key_ref` (supporting BYO `existing_secret_id` so secrets stay out of Terraform state), `PASS23_LOCK_PROXY_MODE = "true"`, and `PASS23_TRUSTED_GEO_PROVIDER = "gcp"`.
