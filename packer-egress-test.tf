resource "github_repository" "packer-egress-test" {
  name        = "packer-egress-test"
  description = "Lambda to test the internet egress endpoints required by Packer"

  allow_merge_commit     = false
  delete_branch_on_merge = true
  auto_init              = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "packer-egress-test-dataworks" {
  repository = github_repository.packer-egress-test.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "packer-egress-test-admin" {
  repository = github_repository.packer-egress-test.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "packer-egress-test-master" {
  pattern        = github_repository.packer-egress-test.default_branch
  repository_id  = github_repository.packer-egress-test.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "packer-egress-test" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.packer-egress-test.name
}

resource "github_actions_secret" "packer-egress-test_github_email" {
  repository      = github_repository.packer-egress-test.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "packer-egress-test_github_username" {
  repository      = github_repository.packer-egress-test.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "packer-egress-test_github_token" {
  repository      = github_repository.packer-egress-test.name
  secret_name     = "CI_GITHUB_TOKEN"
  plaintext_value = var.github_token
}

resource "github_actions_secret" "packer-egress-test_dockerhubpassword" {
  repository      = github_repository.packer-egress-test.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "packer-egress-test_dockerhub_username" {
  repository      = github_repository.packer-egress-test.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "packer-egress-test_snyk_token" {
  repository      = github_repository.packer-egress-test.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}
