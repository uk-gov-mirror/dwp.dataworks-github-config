locals {
  terraform_aws_metric_filter_alarm_pipeline_name = "terraform-aws-metric-filter-alarm"
}
resource "github_repository" "terraform-aws-metric-filter-alarm" {
  name        = "terraform-aws-metric-filter-alarm"
  description = "Terraform module that creates AWS CloudWatch metric filters and alarms"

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

resource "github_team_repository" "terraform-aws-metric-filter-alarm-dataworks" {
  repository = github_repository.terraform-aws-metric-filter-alarm.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform-aws-metric-filter-alarm-admin" {
  repository = github_repository.terraform-aws-metric-filter-alarm.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform-aws-metric-filter-alarm-master" {
  pattern        = github_repository.terraform-aws-metric-filter-alarm.default_branch
  repository_id  = github_repository.terraform-aws-metric-filter-alarm.node_id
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

resource "github_branch_protection" "terraform-aws-metric-filter-alarm-test" {
  repository_id  = github_repository.terraform-aws-metric-filter-alarm.node_id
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

resource "github_issue_label" "terraform-aws-metric-filter-alarm" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform-aws-metric-filter-alarm.name
}


resource "github_repository_webhook" "terraform-aws-metric-filter-alarm" {
  repository = github_repository.terraform-aws-metric-filter-alarm.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_metric_filter_alarm_pipeline_name}/resources/${github_repository.terraform-aws-metric-filter-alarm.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "terraform-aws-metric-filter-alarm-pr" {
  repository = github_repository.terraform-aws-metric-filter-alarm.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_metric_filter_alarm_pipeline_name}/resources/${github_repository.terraform-aws-metric-filter-alarm.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}