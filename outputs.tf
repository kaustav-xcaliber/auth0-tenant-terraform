output "custom_domain_status" {
  value = auth0_custom_domain.this.status
}

output "custom_domain_verification" {
  description = "Create this DNS record, then set verify_custom_domain = true."
  value       = auth0_custom_domain.this.verification
}

output "api_audiences" {
  value = { for k, v in auth0_resource_server.api : k => v.identifier }
}

output "google_connection_id" {
  value = one(auth0_connection.google[*].id)
}

output "event_stream_id" {
  value = auth0_event_stream.webhook.id
}

output "log_stream_id" {
  value = auth0_log_stream.http.id
}
