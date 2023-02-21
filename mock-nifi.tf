resource "github_repository" "mock-nifi" {
  name        = "mock-nifi"
  description = "Mock nifi endpoint - writes posted data to disk."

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

resource "github_team_repository" "mock-nifi-dataworks" {
  repository = github_repository.mock-nifi.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "mock-nifi-admin" {
  repository = github_repository.mock-nifi.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "mock-nifi-master" {
  pattern        = github_repository.mock-nifi.default_branch
  repository_id  = github_repository.mock-nifi.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "mock-nifi" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.mock-nifi.name
}

resource "github_actions_secret" "mock-nifi_dockerhubpassword" {
  repository      = github_repository.mock-nifi.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "mock-nifi_dockerhub_username" {
  repository      = github_repository.mock-nifi.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "mock-nifi_snyk_token" {
  repository      = github_repository.mock-nifi.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}