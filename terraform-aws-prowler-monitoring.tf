locals {
  terraform_aws_prowler_monitoring_pipeline_name = "terraform-aws-prowler-monitoring"
}
resource "github_repository" "terraform-aws-prowler-monitoring" {
  name        = "terraform-aws-prowler-monitoring"
  description = "A collection of log metric filters and alarms to satisfy Prowler Monitoring checks"

  allow_merge_commit     = false
  delete_branch_on_merge = true
  default_branch         = "master"
  has_issues             = true
  topics                 = concat(local.common_topics, local.aws_topics)

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "terraform-aws-prowler-monitoring-dataworks" {
  repository = github_repository.terraform-aws-prowler-monitoring.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform-aws-prowler-monitoring-admin" {
  repository = github_repository.terraform-aws-prowler-monitoring.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform-aws-prowler-monitoring-master" {
  pattern        = github_repository.terraform-aws-prowler-monitoring.default_branch
  repository_id  = github_repository.terraform-aws-prowler-monitoring.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
    pull_request_bypassers = [
      data.github_user.automation_user.node_id
    ]
  }
}

resource "github_branch_protection" "terraform-aws-prowler-monitoring-test" {
  repository_id  = github_repository.terraform-aws-prowler-monitoring.node_id
  pattern        = "test"
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
    pull_request_bypassers = [
      data.github_user.automation_user.node_id
    ]
  }
}

resource "github_issue_label" "terraform-aws-prowler-monitoring" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform-aws-prowler-monitoring.name
}

resource "github_actions_secret" "terraform-aws-prowler-monitoring_dockerhubpassword" {
  repository      = github_repository.terraform-aws-prowler-monitoring.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "terraform-aws-prowler-monitoring_dockerhub_username" {
  repository      = github_repository.terraform-aws-prowler-monitoring.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "terraform-aws-prowler-monitoring_snyk_token" {
  repository      = github_repository.terraform-aws-prowler-monitoring.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_repository_webhook" "terraform-aws-prowler-monitoring" {
  repository = github_repository.terraform-aws-prowler-monitoring.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_prowler_monitoring_pipeline_name}/resources/${github_repository.terraform-aws-prowler-monitoring.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "terraform-aws-prowler-monitoring-pr" {
  repository = github_repository.terraform-aws-prowler-monitoring.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_prowler_monitoring_pipeline_name}/resources/${github_repository.terraform-aws-prowler-monitoring.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}