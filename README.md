# terraform-google-github-workload-identity

Setup Google Cloud Workload Identity Federation for GitHub Actions to authorize Google Cloud via `GITHUB_TOKEN`. With Workload Identity Federation, you don't need to setup Google Cloud service account JSON key in GitHub secrets anymore.

This Terraform provide default values to configure Google Project to trust **token.actions.githubusercontent.com**.


## How to setup Google Cloud IAM workload identity

```tf
module "workload-identity-github" {
  source = "git::https://github.com/aeg-iac/terraform-google-github-workload-identity.git?ref=v1.1.0"

  github_orgs = ["my-org"]
}
```

Variable `github_orgs` contains a list of GitHub organization that allow to use workload identity.

### GitHub Enterprise Server

Use variable `ghe` to also trust one or more GitHub Enterprise Server instances. Each map key becomes a workload identity provider id.

```tf
module "workload-identity-github" {
  source = "git::https://github.com/aeg-iac/terraform-google-github-workload-identity.git?ref=v1.1.0"

  github_orgs = ["my-org"]  # optional, github.com

  ghe = {
    ghes = {
      issuerUri = "https://ghe.example.com/_services/token"
      orgs      = ["my-org"]
      # keys    = [...]  # optional JWKS keys, fetched from <issuerUri>/.well-known/jwks when omitted
    }
  }
}
```

The module needs the `hashicorp/http` provider to fetch the JWKS. Google doesn't accept `x5c`/`x5t` in the JWKS, so they are removed automatically. Example tokens are in [docs](docs).


## How to allow GitHub action authenticate as a Google Serivce Account

You need to add a **principalSet** with role 	
**Workload Identity User** (roles/iam.workloadIdentityUser) to service account IAM policy.

About `principalSet` syntax detail, please check [Google document](https://cloud.google.com/iam/docs/principal-identifiers#v2).

Here is an example to create a service account `github-actions` and add IAM policy by Terraform

```tf
variable "project-id" {
  type = number
  description = "Your google cloud project id"
}

variable "workload-provider-id" {
  type = string
  description = "Your google cloud workload provider id (You can find in this terraform module)"
}

var "ghe-org" {
  type = string
  description = "Your github org name"
}

var "ghe-repo" {
  type = string
  description = "Your github repo name"
}

resource "google_service_account" "gha" {
  account_id   = "github-actions"
  display_name = "GitHub Actions Service Account"
  description = "Service account for GitHub Actions Managed by Terraform"
}

data "google_iam_policy" "gha-iam" {
  binding {
    role    = "roles/iam.workloadIdentityUser"
    members = ["principalSet://iam.googleapis.com/projects/${var.project-id}/locations/global/workloadIdentityPools/${var.workload-provider-id}/attribute.repository/${var.ghe-org}/${var.ghe-repo}"]
  }
}

resource "google_service_account_iam_policy" "gha" {
  service_account_id = google_service_account.gha.name
  policy_data        = data.google_iam_policy.gha-iam.policy_data
}
```


## How to get Google Cloud access token in GitHub Action

```yaml
# Workflow example
on:
jobs:
  sudo:
    name: test
    runs-on: [YOUR_RUNNER]
    permissions:  # Permissions are required to exchange Google cloud service account access token
      id-token: 'write'
      contents: 'read'
    steps:
    - name: Authenticate with Google Cloud
      uses: 'google-github-actions/auth@v3'
      with:
        project_id: my-project
        token_format: access_token
        service_account: github-action@my-project.iam.gserviceaccount.com
        workload_identity_provider: 'projects/123456789012/locations/global/workloadIdentityPools/github/providers/github'
        create_credentials_file: false
```

* **project_id**: Your google cloud project id
* **service_account**: Your google cloud service account email
* **workload_identity_provider**: workload provider, syntax: `projects/{gcp-project-number}/locations/global/workloadIdentityPools/${var.workload-identity-pool-id}/providers/${var.workload-provider-id}`

## Release

### v1.1.0

* Add variable `ghe` to support GitHub Enterprise Server workload identity providers (JWKS fetched from the issuer, or supplied via `keys`)
* Add `hashicorp/http` provider requirement
* `github_orgs` now defaults to `[]`

### v1.0.0

init
