
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
  }
}

resource "google_iam_workload_identity_pool" "main" {
  workload_identity_pool_id = var.workload_identity_pool_id
  display_name              = var.workload_identity_pool_display_name
  description               = "GitHub Action Intergation"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  count = length(var.github_orgs) > 0 ? 1 : 0

  workload_identity_pool_id          = google_iam_workload_identity_pool.main.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "github"

  attribute_mapping = var.attribute_mapping

  attribute_condition = "assertion.repository_owner in ${jsonencode(var.github_orgs)}"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

# GitHub Enterprise Server providers
data "http" "jwks_json" {
  for_each = { for k, v in var.ghe : k => v if v.keys == null }

  url = "${each.value.issuerUri}/.well-known/jwks"

  request_headers = {
    Accept = "application/json"
  }
}

resource "google_iam_workload_identity_pool_provider" "main" {
  for_each = var.ghe

  workload_identity_pool_id          = google_iam_workload_identity_pool.main.workload_identity_pool_id
  workload_identity_pool_provider_id = each.key
  display_name                       = each.key

  attribute_mapping = var.attribute_mapping

  attribute_condition = "assertion.repository_owner in ${jsonencode(each.value.orgs)}"

  oidc {
    issuer_uri = each.value.issuerUri
    # Remote x5c and x5t from jwks_json because Google doesn't support
    jwks_json = jsonencode({
      keys = each.value.keys != null ? each.value.keys : [for el in jsondecode(data.http.jwks_json[each.key].response_body).keys : {
        for k, v in el : k => v if k != "x5c" && k != "x5t"
      }]
    })
  }
}

output "identity_pool_name" {
  value = google_iam_workload_identity_pool.main.name
}
