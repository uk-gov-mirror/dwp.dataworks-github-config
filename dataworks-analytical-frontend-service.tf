locals {
  dataworks-analytical-frontend-service_pipeline_name = "analytical-frontend-service"
}

resource "github_repository" "frontend-service" {
  name        = "dataworks-analytical-frontend-service"
  description = "Frontend service providing user authentication and interface with orchestration service"

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = concat(local.common_topics, local.aws_topics)
  auto_init              = true

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "frontend-service-dataworks" {
  repository = github_repository.frontend-service.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "frontend-service-admin" {
  repository = github_repository.frontend-service.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "frontend-service-master" {
  pattern        = github_repository.frontend-service.default_branch
  repository_id  = github_repository.frontend-service.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "frontend-service" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.frontend-service.name
}

resource "github_actions_secret" "frontend-service-dockerhub-password" {
  repository      = github_repository.frontend-service.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "frontend-service-dockerhub-username" {
  repository      = github_repository.frontend-service.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "frontend-service-snyk-token" {
  repository      = github_repository.frontend-service.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_repository_webhook" "frontend-service" {
  repository = github_repository.frontend-service.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks-analytical-frontend-service_pipeline_name}/resources/${github_repository.frontend-service.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "frontend-service_pr" {
  repository = github_repository.frontend-service.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks-analytical-frontend-service_pipeline_name}/resources/${github_repository.frontend-service.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}


