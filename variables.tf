
variable "workload_identity_pool_id" {
  type    = string
  default = "github"
}

variable "workload_identity_pool_display_name" {
  type    = string
  default = "GitHub"
}

variable "github_orgs" {
  type        = list(string)
  description = "GitHub.com organizations allowed to use workload identity. Empty list disables the github.com provider."
  default     = []
}

variable "ghe" {
  type = map(object({
    issuerUri = string
    orgs      = list(string)
    keys      = optional(list(any), null)
  }))
  description = "GitHub Enterprise Server providers, keyed by provider id. keys: optional JWKS keys; fetched from <issuerUri>/.well-known/jwks when null."
  default     = {}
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
