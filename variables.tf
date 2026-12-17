
variable "workload_identity_pool_id" {
  type    = string
  default = "github"
}

variable "workload_identity_pool_display_name" {
  type    = string
  default = "GitHub"
}

variable "github_orgs" {
  type = list(string)
}

variable "attribute_mapping" {
  type = map(string)
  default = {
    # Example: "repo:my-org/terraform-google-github-workload-identity:pull_request"
    "google.subject" = "assertion.sub"

    # Example: "github-user-id"
    "attribute.actor" = "assertion.actor"

    # Example: "my-org/terraform-google-github-workload-identity"
    "attribute.repository" = "assertion.repository"

    # Example: "my-org"
    "attribute.repository_owner" = "assertion.repository_owner"

    # Example: "refs/pull/299/merge"
    "attribute.ref" = "assertion.ref"

    # Example: "false"
    "attribute.ref_protected" = "assertion.ref_protected"

    # Example: "branch"
    "attribute.ref_type" = "assertion.ref_type"
  }
}
