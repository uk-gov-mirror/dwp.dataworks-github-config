locals {
  aws_ch_pipeline_name = "dataworks-aws-ch"
}

resource "github_repository" "aws_ch" {
  name        = "dataworks-aws-ch"
  description = "EMR template based repository"
  auto_init   = false

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = concat(local.common_topics, local.aws_topics)

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }

  template {
    owner      = var.github_organization
    repository = "dataworks-repo-template-terraform"
  }
}

resource "github_team_repository" "aws_ch_dataworks" {
  repository = github_repository.aws_ch.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "aws_ch_admin" {
  repository = github_repository.aws_ch.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "aws_ch_master" {
  pattern        = github_repository.aws_ch.default_branch
  repository_id  = github_repository.aws_ch.node_id
  enforce_admins = true

  required_status_checks {
    strict   = true
    contexts = ["concourse-ci/status"]
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "aws_ch" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.aws_ch.name
}

resource "null_resource" "aws_ch" {
  triggers = {
    repo = github_repository.aws_ch.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.aws_ch.name} '${github_repository.aws_ch.description}' ${github_repository.aws_ch.template.0.repository}"
  }
}

resource "github_repository_webhook" "aws_ch" {
  repository = github_repository.aws_ch.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.aws_ch_pipeline_name}/resources/${github_repository.aws_ch.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "aws_ch_pr" {
  repository = github_repository.aws_ch.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.aws_ch_pipeline_name}/resources/${github_repository.aws_ch.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}
