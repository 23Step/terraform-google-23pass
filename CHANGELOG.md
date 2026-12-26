# Changelog

All notable changes to `terraform-google-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-26

### Added

- Root module composing `site-guard-cloudrun` and `identity-platform-oidc` behind feature toggles (`enable_site_guard_cloudrun`, `enable_identity_platform_oidc`).
- `modules/site-guard-cloudrun`: Provisions a least-privilege Google Cloud service account, Secret Manager secret with Sydney (`australia-southeast1`) user-managed replication (or BYO `existing_secret_id`), resource-scoped `roles/secretmanager.secretAccessor` IAM binding, Cloud Run v2 service supporting both `authd_only` (internal default) and multi-container `sidecar_proxy` modes with `/readyz` and `/healthz` probes, and opt-in `allUsers` invoker binding (`allow_unauthenticated = false` by default).
- `modules/identity-platform-oidc`: Provisions `google_identity_platform_oauth_idp_config` (`oidc.23pass`) wired to `https://auth.23pass.com` using Authorization Code flow (`response_type { code = true }`) for Firebase Auth / GCP Identity Platform.
- Standalone runnable examples under `examples/complete`, `examples/site-guard-cloudrun-only`, and `examples/identity-platform-oidc-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
