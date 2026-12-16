# 2. API audiences
# Only the audience (resource server) is managed here. Scopes, client grants and
# applications are created at runtime by the operational service; auth0_resource_server
# does not manage scopes, so those runtime changes won't show up as drift.
# Defaults mirror the APIs in dev-uucbb0xnf8fnvv1g.
resource "auth0_resource_server" "api" {
  for_each = var.apis

  name                                            = each.value.name
  identifier                                      = each.value.identifier
  signing_alg                                     = "RS256"
  token_dialect                                   = "access_token"
  token_lifetime                                  = each.value.token_lifetime
  token_lifetime_for_web                          = each.value.token_lifetime_for_web
  allow_offline_access                            = each.value.allow_offline_access
  skip_consent_for_verifiable_first_party_clients = true

  subject_type_authorization {
    user {
      policy = each.value.user_policy
    }
    client {
      policy = each.value.client_policy
    }
  }
}
