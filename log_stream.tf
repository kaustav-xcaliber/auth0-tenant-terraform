# 9. Log stream -> HTTP endpoint
# For Datadog / Splunk / EventBridge etc. change `type` and the sink fields.
resource "auth0_log_stream" "http" {
  name   = "${var.environment}-logs-http"
  type   = "http"
  status = "active"

  filters = [
    for category in var.log_stream_filters : {
      type = "category"
      name = category
    }
  ]

  sink {
    http_endpoint       = var.log_stream_endpoint
    http_content_type   = "application/json"
    http_content_format = "JSONLINES"
    http_authorization  = var.log_stream_authorization
  }
}
