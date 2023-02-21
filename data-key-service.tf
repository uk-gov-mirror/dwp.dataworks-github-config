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

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "data-key-service-dataworks" {
  repository = github_repository.data-key-service.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "data-key-service-admin" {
  repository = github_repository.data-key-service.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "data-key-service-master" {
  pattern        = github_repository.data-key-service.default_branch
  repository_id  = github_repository.data-key-service.node_id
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

resource "github_actions_secret" "data-key-service_dockerhubpassword" {
  repository      = github_repository.data-key-service.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "data-key-service_dockerhub_username" {
  repository      = github_repository.data-key-service.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "data-key-service_snyk_token" {
  repository      = github_repository.data-key-service.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}
