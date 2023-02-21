resource "github_repository" "dataworks-analytical-service-infra" {
  name        = "dataworks-analytical-service-infra"
  description = "Terraform for analytical services infrastructure"
  auto_init   = true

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
}

resource "github_team_repository" "dataworks-analytical-service-infra_dataworks" {
  repository = github_repository.dataworks-analytical-service-infra.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks-analytical-service-infra-admin" {
  repository = github_repository.dataworks-analytical-service-infra.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks-analytical-service-infra_master" {
  pattern        = github_repository.dataworks-analytical-service-infra.default_branch
  repository_id  = github_repository.dataworks-analytical-service-infra.node_id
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

resource "github_issue_label" "dataworks-analytical-service-infra" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks-analytical-service-infra.name
}

resource "github_repository_webhook" "dataworks-analytical-service-infra" {
  repository = github_repository.dataworks-analytical-service-infra.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/analytical-service-infra/resources/${github_repository.dataworks-analytical-service-infra.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "dataworks-analytical-service-infra_pr" {
  repository = github_repository.dataworks-analytical-service-infra.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/analytical-service-infra/resources/${github_repository.dataworks-analytical-service-infra.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

