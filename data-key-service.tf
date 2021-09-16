resource "github_repository" "data-key-service" {
  name        = "data-key-service"
  description = "A service to assist with the generating and decrypting of data keys, backed by either AWS KMS or AWS CloudHSM v2"

  allow_merge_commit     = false
  delete_branch_on_merge = true
  default_branch         = "master"
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true
  }
}

resource "github_team_repository" "data-key-service-dataworks" {
  repository = github_repository.data-key-service.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "data-key-service-admin" {
  repository = github_repository.data-key-service.name
  team_id    = github_team.dataworks_admins.id
  permission = "admin"
}

resource "github_branch_protection" "data-key-service-master" {
  branch         = github_repository.data-key-service.default_branch
  repository     = github_repository.data-key-service.name
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "data-key-service" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.data-key-service.name
}

