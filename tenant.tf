# Tenant settings, matching dev-uucbb0xnf8fnvv1g.
resource "auth0_tenant" "this" {
  friendly_name   = var.tenant_friendly_name
  support_email   = var.support_email
  picture_url     = var.logo_url
  enabled_locales = ["en"]

  flags {
    disable_clickjack_protection_headers = false
    revoke_refresh_token_grant           = false
  }
}
