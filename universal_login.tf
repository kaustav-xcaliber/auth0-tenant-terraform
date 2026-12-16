# 5. Universal Login
# Mirrors dev-uucbb0xnf8fnvv1g as exported on 2026-12-15: new Universal Login,
# identifier-first off, logo + primary/background colours. That tenant has no saved
# branding theme, no custom text and no partials yet; add them below when you have them.
resource "auth0_prompt" "this" {
  universal_login_experience = "new"
  identifier_first           = var.identifier_first
}

resource "auth0_branding" "this" {
  logo_url    = var.logo_url
  favicon_url = var.favicon_url

  colors {
    primary         = var.brand_primary_color
    page_background = var.brand_page_background
  }

  # Custom page template. Partials only render when a page template exists,
  # and both need a verified custom domain.
  dynamic "universal_login" {
    for_each = var.enable_custom_login_page_template ? [1] : []
    content {
      body = file("${path.module}/templates/universal_login/page.html")
    }
  }

  depends_on = [auth0_custom_domain_verification.this]
}

# "Enhance screens with partials": one entry per prompt/screen in var.login_partials.
# Each insertion point is an HTML file under templates/partials/.
resource "auth0_prompt_screen_partial" "this" {
  for_each = var.login_partials

  prompt_type = each.value.prompt
  screen_name = each.value.screen

  insertion_points {
    form_content_start      = try(file("${path.module}/templates/partials/${each.value.insertion_points.form_content_start}"), null)
    form_content_end        = try(file("${path.module}/templates/partials/${each.value.insertion_points.form_content_end}"), null)
    form_footer_start       = try(file("${path.module}/templates/partials/${each.value.insertion_points.form_footer_start}"), null)
    form_footer_end         = try(file("${path.module}/templates/partials/${each.value.insertion_points.form_footer_end}"), null)
    secondary_actions_start = try(file("${path.module}/templates/partials/${each.value.insertion_points.secondary_actions_start}"), null)
    secondary_actions_end   = try(file("${path.module}/templates/partials/${each.value.insertion_points.secondary_actions_end}"), null)
  }

  depends_on = [auth0_branding.this, auth0_prompt.this]
}

# Custom text per prompt and language. Files: templates/custom_text/<prompt>.<lang>.json
resource "auth0_prompt_custom_text" "this" {
  for_each = { for f in fileset("${path.module}/templates/custom_text", "*.json") : trimsuffix(f, ".json") => f }

  prompt   = split(".", each.key)[0]
  language = split(".", each.key)[1]
  body     = file("${path.module}/templates/custom_text/${each.value}")

  depends_on = [auth0_prompt.this]
}
