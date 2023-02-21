resource "github_repository" "snapshot-sender" {
  name        = "snapshot-sender"
  description = "Decrypts and delivers mongo exports created by hbase-to-mongo-export"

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

resource "github_team_repository" "snapshot-sender-dataworks" {
  repository = github_repository.snapshot-sender.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "snapshot-sender-admin" {
  repository = github_repository.snapshot-sender.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "mongo-export-delivery-master" {
  pattern        = github_repository.snapshot-sender.default_branch
  repository_id  = github_repository.snapshot-sender.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "snapshot-sender" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.snapshot-sender.name
}

resource "github_actions_secret" "snapshot-sender_dockerhubpassword" {
  repository      = github_repository.snapshot-sender.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "snapshot-sender_dockerhub_username" {
  repository      = github_repository.snapshot-sender.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "snapshot-sender_snyk_token" {
  repository      = github_repository.snapshot-sender.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}