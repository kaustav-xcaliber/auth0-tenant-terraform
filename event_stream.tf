# 8. Event stream -> webhook
# The token is write-only (never stored in state). To rotate it, change
# event_stream_token and bump event_stream_token_version.
resource "auth0_event_stream" "webhook" {
  name             = "${var.environment}-events-webhook"
  destination_type = "webhook"
  status           = "enabled"
  subscriptions    = var.event_stream_subscriptions

  webhook_configuration {
    webhook_endpoint = var.event_stream_endpoint

    webhook_authorization {
      method           = "bearer"
      token_wo         = var.event_stream_token
      token_wo_version = var.event_stream_token_version
    }
  }
}
