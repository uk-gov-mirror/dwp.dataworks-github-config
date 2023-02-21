locals {
  dataworks_rbac_munge_policies_infra_pipeline_name = "rbac-munge-policies-infra"
}

resource "github_repository" "dataworks_rbac_munge_policies_infra" {
  name        = "dataworks-rbac-munge-policies-infra"
  description = "Infrastructure for an application to create and munge IAM emrfs policies for analytical-env users"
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

resource "github_team_repository" "dataworks_rbac_munge_policies_infra_dataworks" {
  repository = github_repository.dataworks_rbac_munge_policies_infra.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_rbac_munge_policies_infra_admin" {
  repository = github_repository.dataworks_rbac_munge_policies_infra.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_rbac_munge_policies_infra_master" {
  pattern        = github_repository.dataworks_rbac_munge_policies_infra.default_branch
  repository_id  = github_repository.dataworks_rbac_munge_policies_infra.node_id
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

resource "github_issue_label" "dataworks_rbac_munge_policies_infra" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_rbac_munge_policies_infra.name
}

resource "null_resource" "dataworks_rbac_munge_policies_infra" {
  triggers = {
    repo = github_repository.dataworks_rbac_munge_policies_infra.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.dataworks_rbac_munge_policies_infra.name} '${github_repository.dataworks_rbac_munge_policies_infra.description}' ${github_repository.dataworks_rbac_munge_policies_infra.template.0.repository}"
  }
}

resource "github_repository_webhook" "dataworks_rbac_munge_policies_infra" {
  repository = github_repository.dataworks_rbac_munge_policies_infra.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_rbac_munge_policies_infra_pipeline_name}/resources/${github_repository.dataworks_rbac_munge_policies_infra.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "dataworks_rbac_munge_policies_infra_pr" {
  repository = github_repository.dataworks_rbac_munge_policies_infra.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_rbac_munge_policies_infra_pipeline_name}/resources/${github_repository.dataworks_rbac_munge_policies_infra.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}
