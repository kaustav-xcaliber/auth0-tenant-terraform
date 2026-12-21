############################
# Provider / tenant
############################
variable "auth0_domain" {
  description = "Canonical tenant domain (e.g. my-tenant.us.auth0.com). Do NOT use the custom domain here."
  type        = string
  default     = null
}

variable "auth0_client_id" {
  description = "Client ID of the bootstrap M2M app authorized for the Management API."
  type        = string
  default     = null
}

variable "auth0_client_secret" {
  description = "Client secret of the bootstrap M2M app."
  type        = string
  sensitive   = true
  default     = null
}

variable "environment" {
  description = "Environment name, used in resource names (dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "tenant_friendly_name" {
  description = "Display name of the tenant shown on login pages and emails."
  type        = string
}

variable "support_email" {
  description = "Support email shown to end users."
  type        = string
  default     = null
}

############################
# 1. Custom domain
############################
variable "custom_domain" {
  description = "Custom domain for the tenant, e.g. auth.example.com."
  type        = string
}

variable "verify_custom_domain" {
  description = "Set to true once the CNAME from the custom_domain_verification output exists in DNS."
  type        = bool
  default     = false
}

############################
# 2. APIs
############################
variable "apis" {
  description = "API audiences (resource servers), keyed by a short name. No scopes."
  type = map(object({
    name                   = string
    identifier             = string # the audience
    token_lifetime         = optional(number, 86400)
    token_lifetime_for_web = optional(number, 7200)
    allow_offline_access   = optional(bool, false)
    user_policy            = optional(string, "allow_all")            # allow_all | deny_all | require_client_grant
    client_policy          = optional(string, "require_client_grant") # deny_all | require_client_grant
  }))
}

############################
# 3. SMTP
############################
variable "smtp_host" {
  type = string
}

variable "smtp_port" {
  type    = number
  default = 587
}

variable "smtp_user" {
  type = string
}

variable "smtp_pass" {
  type      = string
  sensitive = true
}

variable "email_from_address" {
  description = "Default From address, e.g. no-reply@example.com."
  type        = string
}

variable "email_from_name" {
  type    = string
  default = "XCaliber Health"
}

############################
# 4. Google social login
############################
variable "google_client_id" {
  description = "OAuth 2.0 client ID from Google Cloud Console."
  type        = string
}

variable "google_client_secret" {
  type      = string
  sensitive = true
}

############################
# 5. Universal Login / branding
############################
variable "logo_url" {
  type = string
}

variable "favicon_url" {
  type    = string
  default = null
}

variable "brand_primary_color" {
  type    = string
  default = "#635dff"
}

variable "brand_page_background" {
  type    = string
  default = "#FFFFFF"
}

variable "identifier_first" {
  type    = bool
  default = false
}

variable "login_partials" {
  description = "Universal Login partials. insertion_points values are file names under templates/partials/."
  type = map(object({
    prompt           = string
    screen           = string
    insertion_points = map(string)
  }))
  default = {}
}

variable "enable_custom_login_page_template" {
  description = "Upload templates/universal_login/page.html. Needs a verified custom domain and a paid plan."
  type        = bool
  default     = false
}

############################
# 6. Email templates
############################
variable "email_result_url" {
  description = "Where users land after verifying email / resetting password."
  type        = string
}

############################
# 8. Event stream
############################
variable "event_stream_endpoint" {
  description = "HTTPS endpoint that receives Auth0 events."
  type        = string
}

variable "event_stream_token" {
  description = "Bearer token Auth0 sends to the event stream webhook."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "event_stream_token_version" {
  description = "Bump this number to push a new event_stream_token (write-only argument)."
  type        = number
  default     = 1
}

variable "event_stream_subscriptions" {
  type = list(string)
  default = [
    "user.created",
    "user.updated",
    "user.deleted",
  ]
}

############################
# 9. Log stream
############################
variable "log_stream_endpoint" {
  description = "HTTPS endpoint that receives tenant logs."
  type        = string
}

variable "log_stream_authorization" {
  description = "Value sent in the Authorization header, e.g. 'Bearer xyz'."
  type        = string
  sensitive   = true
}

variable "log_stream_filters" {
  description = "Log categories to stream. Empty list = all logs."
  type        = list(string)
  default     = []
}

variable "enable_smtp" {
  description = "Manage the custom SMTP provider and the email templates (templates need a provider). Set false to skip both."
  type        = bool
  default     = true
}

variable "enable_google" {
  description = "Manage the google-oauth2 connection. Set false to leave the tenant's existing one untouched."
  type        = bool
  default     = true
}
