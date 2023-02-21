locals {
  dataworks_rbac_munge_policies_pipeline_name = "dataworks-rbac-munge-policies"
}

resource "github_repository" "dataworks_rbac_munge_policies" {
  name        = "dataworks-rbac-munge-policies"
  description = "An application to create and manage IAM policies for emrfs for analytical-env users"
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

resource "github_team_repository" "dataworks_rbac_munge_policies_dataworks" {
  repository = github_repository.dataworks_rbac_munge_policies.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_rbac_munge_policies_admin" {
  repository = github_repository.dataworks_rbac_munge_policies.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_rbac_munge_policies_master" {
  pattern        = github_repository.dataworks_rbac_munge_policies.default_branch
  repository_id  = github_repository.dataworks_rbac_munge_policies.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_rbac_munge_policies" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_rbac_munge_policies.name
}

resource "null_resource" "dataworks_rbac_munge_policies" {
  triggers = {
    repo = github_repository.dataworks_rbac_munge_policies.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.dataworks_rbac_munge_policies.name} '${github_repository.dataworks_rbac_munge_policies.description}' ${github_repository.dataworks_rbac_munge_policies.template.0.repository}"
  }
}

resource "github_actions_secret" "dataworks_rbac_munge_policies_dockerhub_password" {
  repository      = github_repository.dataworks_rbac_munge_policies.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "dataworks_rbac_munge_policies_dockerhub_username" {
  repository      = github_repository.dataworks_rbac_munge_policies.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "dataworks_rbac_munge_policies_snyk_token" {
  repository      = github_repository.dataworks_rbac_munge_policies.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_actions_secret" "dataworks_rbac_munge_policies_github_email" {
  repository      = github_repository.dataworks_rbac_munge_policies.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "dataworks_rbac_munge_policies_github_username" {
  repository      = github_repository.dataworks_rbac_munge_policies.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_repository_webhook" "dataworks_rbac_munge_policies" {
  repository = github_repository.dataworks_rbac_munge_policies.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_rbac_munge_policies_pipeline_name}/resources/${github_repository.dataworks_rbac_munge_policies.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "dataworks_rbac_munge_policies_pr" {
  repository = github_repository.dataworks_rbac_munge_policies.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.dataworks_rbac_munge_policies_pipeline_name}/resources/${github_repository.dataworks_rbac_munge_policies.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}
