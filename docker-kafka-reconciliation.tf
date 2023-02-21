resource "github_repository" "dataworks_kafka_reconciliation" {
  name                   = "docker-kafka-reconciliation"
  description            = "Repo for Dataworks Kafka reconciliation Docker image"
  auto_init              = true
  is_template            = true
  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }

  template {
    owner      = var.github_organization
    repository = "dataworks-repo-template"
  }
}

resource "github_team_repository" "dataworks_kafka_reconciliation_dataworks" {
  repository = github_repository.dataworks_kafka_reconciliation.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_kafka_reconciliation-admin" {
  repository = github_repository.dataworks_kafka_reconciliation.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_kafka_reconciliation_master" {
  pattern        = github_repository.dataworks_kafka_reconciliation.default_branch
  repository_id  = github_repository.dataworks_kafka_reconciliation.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_kafka_reconciliation" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_kafka_reconciliation.name
}

resource "github_actions_secret" "dataworks_kafka_reconciliation_dockerhub_password" {
  repository      = github_repository.dataworks_kafka_reconciliation.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "dataworks_kafka_reconciliation_dockerhub_username" {
  repository      = github_repository.dataworks_kafka_reconciliation.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "dataworks_kafka_reconciliation_snyk_token" {
  repository      = github_repository.dataworks_kafka_reconciliation.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_actions_secret" "dataworks_kafka_reconciliation_github_email" {
  repository      = github_repository.dataworks_kafka_reconciliation.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "dataworks_kafka_reconciliation_github_username" {
  repository      = github_repository.dataworks_kafka_reconciliation.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

