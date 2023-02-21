resource "github_repository" "dataworks_batch_job_handler" {
  name        = "dataworks-batch-job-handlers"
  description = "An AWS lambda which receives SNS messages from batch job status changes and handles them."
  auto_init   = false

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

resource "github_team_repository" "dataworks_batch_job_handler_dataworks" {
  repository = github_repository.dataworks_batch_job_handler.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_batch_job_handler-admin" {
  repository = github_repository.dataworks_batch_job_handler.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_batch_job_handler_master" {
  pattern        = github_repository.dataworks_batch_job_handler.default_branch
  repository_id  = github_repository.dataworks_batch_job_handler.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_batch_job_handler" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_batch_job_handler.name
}

resource "null_resource" "dataworks_batch_job_handler" {
  triggers = {
    repo = github_repository.dataworks_batch_job_handler.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.dataworks_batch_job_handler.name} '${github_repository.dataworks_batch_job_handler.description}' ${github_repository.dataworks_batch_job_handler.template.0.repository}"
  }
}

resource "github_actions_secret" "dataworks_batch_job_github_email" {
  repository      = github_repository.dataworks_batch_job_handler.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "dataworks_batch_job_github_username" {
  repository      = github_repository.dataworks_batch_job_handler.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "dataworks_batch_job_handler_snyk_token" {
  repository      = github_repository.dataworks_batch_job_handler.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}
