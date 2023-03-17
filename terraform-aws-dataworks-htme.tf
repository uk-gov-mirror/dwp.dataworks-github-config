locals {
  terraform_aws_dataworks_htme_pipeline_name = "terraform-aws-dataworks-htme"
}
resource "github_repository" "terraform-aws-dataworks-htme" {
  name        = "terraform-aws-dataworks-htme"
  description = "A Terraform module to deploy the DataWorks Hbase to Mongo Export application in Amazon Web Services (AWS)."

  allow_merge_commit     = false
  delete_branch_on_merge = true
  default_branch         = "main"
  has_issues             = true
  topics                 = concat(local.common_topics, local.aws_topics)

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "terraform-aws-dataworks-htme-dataworks" {
  repository = github_repository.terraform-aws-dataworks-htme.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform-aws-dataworks-htme-admin" {
  repository = github_repository.terraform-aws-dataworks-htme.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform-aws-dataworks-htme-master" {
  pattern        = github_repository.terraform-aws-dataworks-htme.default_branch
  repository_id  = github_repository.terraform-aws-dataworks-htme.node_id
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

resource "github_branch_protection" "terraform-aws-dataworks-htme-test" {
  repository_id  = github_repository.terraform-aws-dataworks-htme.node_id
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
resource "github_issue_label" "terraform-aws-dataworks-htme" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform-aws-dataworks-htme.name
}


resource "github_repository_webhook" "terraform-aws-dataworks-htme" {
  repository = github_repository.terraform-aws-dataworks-htme.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_dataworks_htme_pipeline_name}/resources/${github_repository.terraform-aws-dataworks-htme.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "terraform-aws-dataworks-htme-pr" {
  repository = github_repository.terraform-aws-dataworks-htme.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_dataworks_htme_pipeline_name}/resources/${github_repository.terraform-aws-dataworks-htme.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}