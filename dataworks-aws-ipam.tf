locals {
  dataworks_aws_ipam_pipeline_name = "dataworks-aws-ipam"
}

resource "github_repository" "dataworks_aws_ipam" {
  name        = "dataworks-aws-ipam"
  description = "Dataworks AWS IPAM manamement repository."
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

resource "github_team_repository" "dataworks_aws_ipam_dataworks" {
  repository = github_repository.dataworks_aws_ipam.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_aws_ipam-admin" {
  repository = github_repository.dataworks_aws_ipam.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_aws_ipam_master" {
  pattern        = github_repository.dataworks_aws_ipam.default_branch
  repository_id  = github_repository.dataworks_aws_ipam.node_id
  enforce_admins = false

  required_status_checks {
    strict   = true
    contexts = ["concourse-ci/status"]
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_aws_ipam" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_aws_ipam.name
}

resource "null_resource" "dataworks_aws_ipam" {
  triggers = {
    repo = github_repository.dataworks_aws_ipam.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.dataworks_aws_ipam.name} '${github_repository.dataworks_aws_ipam.description}' ${github_repository.dataworks_aws_ipam.template.0.repository}"
  }
}

resource "github_repository_webhook" "dataworks_aws_ipam" {
  repository = github_repository.dataworks_aws_ipam.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_aws_ipam_pipeline_name}/resources/${github_repository.dataworks_aws_ipam.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "dataworks_aws_ipam_pr" {
  repository = github_repository.dataworks_aws_ipam.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_aws_ipam_pipeline_name}/resources/${github_repository.dataworks_aws_ipam.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}
