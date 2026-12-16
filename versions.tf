terraform {
  # 1.11+ is needed for write-only arguments (token_wo on the event stream).
  required_version = ">= 1.11.0"

  required_providers {
    auth0 = {
      source  = "auth0/auth0"
      version = "~> 1.64"
    }
  }

  # Recommended: keep state remote and encrypted, it contains secrets.
  # backend "s3" {
  #   bucket         = "my-tf-state"
  #   key            = "auth0/prod/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-locks"
  # }
}

# The provider authenticates with a "bootstrap" Machine-to-Machine app that you
# create once by hand in the new tenant and authorize for the Auth0 Management
# API with all scopes. Prefer env vars instead of tfvars:
#   export AUTH0_DOMAIN=my-tenant.us.auth0.com
#   export AUTH0_CLIENT_ID=...
#   export AUTH0_CLIENT_SECRET=...
provider "auth0" {
  domain        = var.auth0_domain
  client_id     = var.auth0_client_id
  client_secret = var.auth0_client_secret
  debug         = false
}
