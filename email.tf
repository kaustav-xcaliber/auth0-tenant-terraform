# 3. Custom SMTP provider
resource "auth0_email_provider" "smtp" {
  count                = var.enable_smtp ? 1 : 0
  name                 = "smtp"
  enabled              = true
  default_from_address = var.email_from_address

  credentials {
    smtp_host = var.smtp_host
    smtp_port = var.smtp_port
    smtp_user = var.smtp_user
    smtp_pass = var.smtp_pass
  }
}

# 6. Custom email templates (Liquid). Bodies live in templates/email/*.html and come
# from "Auth0 email template customization.zip".
#
# Each body hard-codes its expiry text ({% assign link_expiry = "..." %}); keep
# `lifetime` below in step with it if you change either.
#
# templates/email/not_wired/password_changed.html has no Auth0 template type to attach
# to (Auth0 doesn't send a "password changed" notice); it needs a post-change-password
# Action plus a mail sender to be used.
locals {
  email_templates = {
    verify_email = {
      subject  = "Confirm your email address"
      file     = "verify_email.html"
      lifetime = 432000 # 5 days
    }
    reset_email = {
      subject  = "Reset your password"
      file     = "reset_email.html"
      lifetime = 18000 # 5 hours
    }
    # Organization invitations. Link lifetime comes from the invitation's ttl_sec
    # (Auth0 default 7 days), not from this template.
    user_invitation = {
      subject  = "You've been invited to join {{ organization.display_name }}"
      file     = "user_invitation.html"
      lifetime = null
    }
  }
}

resource "auth0_email_template" "this" {
  for_each = var.enable_smtp ? local.email_templates : {}

  template                = each.key
  enabled                 = true
  syntax                  = "liquid"
  from                    = "${var.email_from_name} <${var.email_from_address}>"
  subject                 = each.value.subject
  body                    = file("${path.module}/templates/email/${each.value.file}")
  result_url              = var.email_result_url
  url_lifetime_in_seconds = each.value.lifetime

  # Templates can only be created after an email provider exists.
  depends_on = [auth0_email_provider.smtp]
}
