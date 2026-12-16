# 1. Custom domain
#
# Two-step rollout:
#   a) terraform apply                       -> creates the domain, outputs the CNAME
#   b) add the CNAME in your DNS provider, set verify_custom_domain = true, apply again
resource "auth0_custom_domain" "this" {
  domain     = var.custom_domain
  type       = "auth0_managed_certs"
  tls_policy = "recommended"
}

resource "auth0_custom_domain_verification" "this" {
  count            = var.verify_custom_domain ? 1 : 0
  custom_domain_id = auth0_custom_domain.this.id

  timeouts {
    create = "15m"
  }
}

# If your DNS is in Terraform too, create the record here instead, e.g. Route 53:
#
# resource "aws_route53_record" "auth0" {
#   zone_id = var.route53_zone_id
#   name    = var.custom_domain
#   type    = upper(auth0_custom_domain.this.verification[0].methods[0].name)
#   ttl     = 300
#   records = [auth0_custom_domain.this.verification[0].methods[0].record]
# }
