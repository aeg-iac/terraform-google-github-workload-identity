
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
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

output "identity_pool_name" {
  value = google_iam_workload_identity_pool.main.name
}
