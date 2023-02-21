resource "github_repository" "rstudiooss" {
  name        = "docker-rstudio-oss"
  description = "Docker image for RStudio OSS and assocaited dependancies."
  auto_init   = true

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
    repository = "dataworks-repo-template-docker"
  }
}

resource "github_team_repository" "rstudiooss_dataworks" {
  repository = github_repository.rstudiooss.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "rstudiooss-admin" {
  repository = github_repository.rstudiooss.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "rstudiooss_master" {
  pattern        = github_repository.rstudiooss.default_branch
  repository_id  = github_repository.rstudiooss.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "rstudiooss" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.rstudiooss.name
}

resource "null_resource" "rstudiooss" {
  triggers = {
    repo = github_repository.rstudiooss.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.rstudiooss.name} '${github_repository.rstudiooss.description}' ${github_repository.rstudiooss.template[0].repository}"
  }
}

resource "github_actions_secret" "rstudiooss_dockerhub_password" {
  repository      = github_repository.rstudiooss.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "rstudiooss_dockerhub_username" {
  repository      = github_repository.rstudiooss.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "rstudiooss_snyk_token" {
  repository      = github_repository.rstudiooss.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_actions_secret" "rstudiooss_slack_webhook" {
  repository      = github_repository.rstudiooss.name
  secret_name     = "SLACK_WEBHOOK"
  plaintext_value = var.slack_webhook_url
}

