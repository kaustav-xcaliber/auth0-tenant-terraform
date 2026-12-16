# Auth0 tenant bootstrap (Terraform)

| # | What | File |
|---|------|------|
| 1 | Custom domain (+ optional verification) | `custom_domain.tf` |
| 2 | API audiences: control plane, data plane, system (no scopes) | `apis.tf` |
| 3 | Custom SMTP provider | `email.tf` |
| 4 | Google OAuth 2.0 social connection | `google.tf` |
| 5 | Universal Login: new UX, logo/colours, partials, custom text, optional page template | `universal_login.tf`, `templates/partials/`, `templates/custom_text/` |
| 6 | Email templates from the zip: verify_email, reset_email, user_invitation | `email.tf`, `templates/email/` |
| 7 | Actions from dev: Post login, inject-custom-claims-for-control-plane, Modify Token Payload | `actions.tf`, `actions/` |
| 8 | Event stream -> webhook | `event_stream.tf` |
| 9 | Log stream -> HTTP | `log_stream.tf` |
| – | Tenant settings | `tenant.tf` |

## Out of scope: applications
Applications, client grants, API scopes and which apps can use each connection
are created at runtime by the operational service. This project never touches them,
so the Google connection exists but isn't enabled for any app until that service does it.

## One-time manual step
In the tenant: **Applications -> Create Application -> Machine to Machine**, name it
`terraform`, and authorize it for the **Auth0 Management API** with all scopes.

## Test locally
1. `.env` (git-ignored, already created from `.env.example`): fill in `AUTH0_CLIENT_ID`,
   `AUTH0_CLIENT_SECRET` and the `TF_VAR_*` secrets.
2. `terraform.tfvars` (git-ignored, already created from the example): set SMTP host/user,
   Google client ID, event/log stream endpoints, and so on.
3. Run:

```bash
source .env
terraform init
terraform plan
```

Run `terraform apply` only after checking the plan. Pointed at an existing tenant, it
changes that tenant.

## Custom domain rollout
1. First apply creates the domain; read `terraform output custom_domain_verification`.
2. Add that CNAME in DNS.
3. Set `verify_custom_domain = true` and apply again.
4. Optional: set `enable_custom_login_page_template = true` (needs a verified domain and a paid plan).

Add `https://<custom_domain>/login/callback` as an authorized redirect URI on the Google OAuth client.

## Notes
- Every tenant already has a `google-oauth2` connection (dev uses it today). Adopt it before
  the first apply, or the create will fail: `terraform import auth0_connection.google con_XXXX`
  (connection ID from Authentication -> Social -> google-oauth2).
- Requires Terraform >= 1.11 (the event stream token is a write-only argument and never lands in state).
  Rotate it by changing the token and bumping `event_stream_token_version`.
- Other secrets (SMTP password, Google secret, log stream auth, action secrets) are stored in state:
  use an encrypted remote backend (see `versions.tf`).
- For more environments, use one workspace or one tfvars file per tenant.

## Where the values came from
`export/` (git-ignored) holds an `a0deploy` export of dev-uucbb0xnf8fnvv1g taken on
2026-12-15; Actions code, API settings and branding were
copied from it. Re-export any time with:

```bash
a0deploy export -c a0deploy.config.json -f yaml -o export
```

At export time dev had no saved branding theme, no partials, no custom text, no SMTP
provider, and only `user_invitation` customised. Add the rest via `templates/partials/`,
`templates/custom_text/` and `local.email_templates` in `email.tf`.
