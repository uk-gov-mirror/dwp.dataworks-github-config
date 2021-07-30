locals {
  dataworks_athena_reconciliation_launcher_pipeline_name = "athena-reconciliation-launcher"
}

resource "github_repository" "dataworks_athena_reconciliation_launcher" {
  name             = "dataworks-athena-reconciliation-launcher"
  description      = "A Lambda which triggers from AWS Glue success events and kicks off required AWS Batch jobs."
  auto_init        = false

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true
  }

  template {
    owner = var.github_organization
    repository = "dataworks-repo-template"
  }
}

resource "github_team_repository" "dataworks_athena_reconciliation_launcher_dataworks" {
  repository = github_repository.dataworks_athena_reconciliation_launcher.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_branch_protection" "dataworks_athena_reconciliation_launcher_master" {
  branch         = github_repository.dataworks_athena_reconciliation_launcher.default_branch
  repository     = github_repository.dataworks_athena_reconciliation_launcher.name
  enforce_admins = false

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_athena_reconciliation_launcher" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_athena_reconciliation_launcher.name
}

resource "null_resource" "dataworks_athena_reconciliation_launcher" {
  triggers = {
    repo = github_repository.dataworks_athena_reconciliation_launcher.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.dataworks_athena_reconciliation_launcher.name} '${github_repository.dataworks_athena_reconciliation_launcher.description}' ${github_repository.dataworks_athena_reconciliation_launcher.template.0.repository}"
  }
}

resource "github_repository_webhook" "dataworks_athena_reconciliation_launcher" {
  repository = github_repository.dataworks_athena_reconciliation_launcher.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_athena_reconciliation_launcher_pipeline_name}/resources/${github_repository.dataworks_athena_reconciliation_launcher.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "dataworks_athena_reconciliation_launcher_pr" {
  repository = github_repository.dataworks_athena_reconciliation_launcher.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_athena_reconciliation_launcher_pipeline_name}/resources/${github_repository.dataworks_athena_reconciliation_launcher.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }

resource "github_actions_secret" "dataworks_athena_reconciliation_launcher_terraform_version" {
  repository      = github_repository.dataworks_athena_reconciliation_launcher.name
  secret_name     = "TERRAFORM_VERSION"
  plaintext_value = var.terraform_12_version
}

resource "github_actions_secret" "dataworks_athena_reconciliation_launcher_github_email" {
  repository      = github_repository.dataworks_athena_reconciliation_launcher.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "dataworks_athena_reconciliation_launcher_github_username" {
  repository      = github_repository.dataworks_athena_reconciliation_launcher.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "dataworks_athena_reconciliation_launcher_github_token" {
  repository      = github_repository.dataworks_athena_reconciliation_launcher.name
  secret_name     = "CI_GITHUB_TOKEN"
  plaintext_value = var.github_token
}
