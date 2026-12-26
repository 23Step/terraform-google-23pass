# Terraform & OpenTofu Module: Google Cloud for 23Pass, 23Verify & 23Vault

[![CI](https://github.com/23Step/terraform-google-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-google-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for integrating **Google Cloud Platform (GCP)** (`hashicorp/google` `v6.x`) with the **23Step** identity & trust suite — **23Pass**, **23Verify**, and **23Vault**.

## Site Guard vs. 3FA Login (Clear Separation)

This repository separates 23Pass's two Google Cloud integration patterns into independent, composable submodules:

- **Zero-Code Site Guard on Cloud Run v2 (`modules/site-guard-cloudrun`)**: Deploys `ghcr.io/23step/23pass-authd:latest` in **Sydney (`australia-southeast1`)** by default with a dedicated least-privilege service account, Australian-resident Secret Manager replication, and both internal `authd_only` and multi-container `sidecar_proxy` modes.
- **3FA Login for Firebase Auth / Identity Platform (`modules/identity-platform-oidc`)**: Wires **Google Cloud Identity Platform / Firebase Auth** to `https://auth.23pass.com` (`oidc.23pass`) using Authorization Code flow (`response_type { code = true }`).

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/google` | Composes `site-guard-cloudrun` and `identity-platform-oidc` behind explicit feature toggles (`enable_site_guard_cloudrun`, `enable_identity_platform_oidc`) |
| **Cloud Run v2 Site Guard** | `23Step/23pass/google//modules/site-guard-cloudrun` | Least-privilege `google_service_account`, Sydney-replicated `google_secret_manager_secret` (or BYO ID), resource-scoped `secretAccessor` IAM binding, `google_cloud_run_v2_service` (`authd_only` or `sidecar_proxy`), and opt-in `allUsers` invoker |
| **Identity Platform OIDC (3FA)** | `23Step/23pass/google//modules/identity-platform-oidc` | `google_identity_platform_oauth_idp_config` (`oidc.23pass`) wired to `https://auth.23pass.com` with Authorization Code flow and Firebase callback URI output |

## Quick Start

### 1. Sydney Cloud Run v2 Site Guard (`23pass-authd`)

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

### 2. Google Cloud Identity Platform / Firebase Auth OIDC (23Pass 3FA Login)

```hcl
module "identity_platform_oidc" {
  source  = "23Step/23pass/google//modules/identity-platform-oidc"
  version = "~> 1.0"

  project_id                = var.gcp_project_id
  pass23_oidc_client_id     = var.pass23_oidc_client_id
  pass23_oidc_client_secret = var.pass23_oidc_client_secret
}
```

After applying, register `module.identity_platform_oidc.firebase_callback_uri` (`https://<project_id>.firebaseapp.com/__/auth/handler`) in **23Pass Dashboard -> Login & OIDC -> Allowed Redirect URIs**.

## Security Highlights

- **Australian data sovereignty by default**: Both Cloud Run v2 and Secret Manager `user_managed` replication default to `australia-southeast1` (Sydney).
- **Resource-scoped IAM**: Grants `roles/secretmanager.secretAccessor` exclusively on the single 23Pass secret resource to a dedicated Cloud Run service account.
- **Safe-by-default ingress & authentication**: `authd_only` defaults to `INGRESS_TRAFFIC_INTERNAL_ONLY` and `allow_unauthenticated = false`; `PASS23_LOCK_PROXY_MODE = "true"` and `PASS23_TRUSTED_GEO_PROVIDER = "gcp"` are enforced out of the box.
- **Zero-state-secret support**: Pass `existing_secret_id` (or leave `pass23_secret_key = null` and populate out-of-band) to keep `PASS23_SECRET_KEY` completely out of Terraform state.

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `hashicorp/google` | `>= 6.0.0, < 7.0.0` |

## Examples

- [`examples/complete`](examples/complete) — Both Sydney Cloud Run v2 Site Guard and Identity Platform OIDC in one configuration
- [`examples/site-guard-cloudrun-only`](examples/site-guard-cloudrun-only) — Minimal Sydney Cloud Run v2 `23pass-authd` internal service
- [`examples/identity-platform-oidc-only`](examples/identity-platform-oidc-only) — Minimal Firebase Auth / Identity Platform OIDC (`oidc.23pass`) setup

## Testing & CI Security

- **Fork-safe zero-secret CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml))**: Runs on `push` and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, `persist-credentials: false`, and zero GCP credentials. Executes `terraform fmt`/`validate`/`test`, `tofu validate`/`test` (inline `mock_provider` tests in [`tests/`](tests/)), `tflint`, and a real zero-secret runtime E2E (`e2e-authd-runtime`) running `ghcr.io/23step/23pass-authd:latest` (`--read-only`) with the exact Cloud Run environment (`PASS23_TRUSTED_GEO_PROVIDER=gcp`, `PASS23_LOCK_PROXY_MODE=true`) against a local mock 23Pass policy server.
- **Maintainer-only live sandbox E2E ([`.github/workflows/e2e-live.yml`](.github/workflows/e2e-live.yml))**: `workflow_dispatch`-only with strict `choice` inputs, guarded by `github.repository_owner == '23Step' && github.ref == 'refs/heads/main'` and isolated to the protected `e2e-sandbox` GitHub Environment using keyless GCP Workload Identity Federation (`id-token: write` scoped strictly to the job) in Sydney (`australia-southeast1`). Applies ephemeral `e2e-<run_id>` resources, asserts zero drift, and guarantees teardown in `if: always()`.
- **Supply-chain hardening**: Every GitHub Action across all workflows is pinned to an immutable full 40-character commit SHA.

## Official 23Step Terraform & OpenTofu Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 9 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 9 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
