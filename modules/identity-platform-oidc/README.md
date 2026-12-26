# Google Cloud Identity Platform / Firebase Auth OIDC — 23Pass 3FA Login

Provisions **23Pass** as an OpenID Connect (OIDC) Identity Provider (`oidc.23pass`) in **Google Cloud Identity Platform / Firebase Auth** using Authorization Code flow (`response_type { code = true }`).

## What This Module Creates

- **Identity Platform OAuth OIDC Provider** (`google_identity_platform_oauth_idp_config`) configured with:
  - `name = "oidc.23pass"` (customizable via `provider_id_suffix`)
  - `issuer = "https://auth.23pass.com"`
  - `response_type { code = true }` (Authorization Code flow)

## Usage

```hcl
module "identity_platform_oidc" {
  source  = "23Step/23pass/google//modules/identity-platform-oidc"
  version = "~> 1.0"

  project_id                = var.gcp_project_id
  pass23_oidc_client_id     = var.pass23_oidc_client_id
  pass23_oidc_client_secret = var.pass23_oidc_client_secret
}
```

## 23Pass Dashboard Setup

Register `module.identity_platform_oidc.firebase_callback_uri` (`https://<project_id>.firebaseapp.com/__/auth/handler`, or your custom Firebase Auth domain's `/__/auth/handler`) in **23Pass Dashboard -> Login & OIDC -> Allowed Redirect URIs**.
