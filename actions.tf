# 7. Actions — copied from dev-uucbb0xnf8fnvv1g (export of 2026-12-15).
# Runtimes are upgraded to node22 (dev still runs two of them on node18, which is end-of-life).
locals {
  actions = {
    post_login = {
      name    = "Post login"
      file    = "post_login.js"
      trigger = { id = "post-login", version = "v3" }
    }
    inject_custom_claims_for_control_plane = {
      name    = "inject-custom-claims-for-control-plane"
      file    = "inject_custom_claims_for_control_plane.js"
      trigger = { id = "credentials-exchange", version = "v2" }
    }
    # Deployed in dev but not bound to any trigger.
    modify_token_payload = {
      name    = "Modify Token Payload"
      file    = "modify_token_payload.js"
      trigger = { id = "post-login", version = "v3" }
    }
  }
}

resource "auth0_action" "this" {
  for_each = local.actions

  name    = each.value.name
  runtime = "node22"
  deploy  = true
  code    = file("${path.module}/actions/${each.value.file}")

  supported_triggers {
    id      = each.value.trigger.id
    version = each.value.trigger.version
  }
}

# Trigger bindings, same order and display names as dev.
resource "auth0_trigger_actions" "post_login" {
  trigger = "post-login"

  actions {
    id           = auth0_action.this["post_login"].id
    display_name = "Post login"
  }
}

resource "auth0_trigger_actions" "credentials_exchange" {
  trigger = "credentials-exchange"

  actions {
    id           = auth0_action.this["inject_custom_claims_for_control_plane"].id
    display_name = "inject-custom-claims-binding-control-plane"
  }
}
