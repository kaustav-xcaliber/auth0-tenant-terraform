# 4. Google OAuth 2.0 social connection
#
# NOTE: new tenants already contain a "google-oauth2" connection that uses
# Auth0's dev keys. Either delete it in the dashboard before the first apply, or
# adopt it:  terraform import auth0_connection.google <con_xxxxxxxx>
#
# In Google Cloud Console -> APIs & Services -> Credentials, create an
# "OAuth client ID" (Web application) with redirect URI:
#   https://<custom_domain>/login/callback
#   https://<tenant>.auth0.com/login/callback   (keep while the custom domain is pending)
#
# Which applications may use this connection is left to the operational service.
resource "auth0_connection" "google" {
  count    = var.enable_google ? 1 : 0
  name     = "google-oauth2"
  strategy = "google-oauth2"

  options {
    client_id                = var.google_client_id
    client_secret            = var.google_client_secret
    scopes                   = ["email", "profile"]
    set_user_root_attributes = "on_each_login"
  }
}
