locals {
  terraform_aws_vpc_pipeline_name = "terraform-aws-vpc"
}
resource "github_repository" "terraform-aws-vpc" {
  name        = "terraform-aws-vpc"
  description = "A Terraform module to create an AWS VPC with consistent features"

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

resource "github_team_repository" "terraform-aws-vpc-dataworks" {
  repository = github_repository.terraform-aws-vpc.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform-aws-vpc-admin" {
  repository = github_repository.terraform-aws-vpc.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform-aws-vpc-master" {
  pattern        = github_repository.terraform-aws-vpc.default_branch
  repository_id  = github_repository.terraform-aws-vpc.node_id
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

resource "github_branch_protection" "terraform-aws-vpc-test" {
  repository_id  = github_repository.terraform-aws-vpc.node_id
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

resource "github_issue_label" "terraform-aws-vpc" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform-aws-vpc.name
}

resource "github_actions_secret" "terraform-aws-vpc_dockerhubpassword" {
  repository      = github_repository.terraform-aws-vpc.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "terraform-aws-vpc_dockerhub_username" {
  repository      = github_repository.terraform-aws-vpc.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "terraform-aws-vpc_snyk_token" {
  repository      = github_repository.terraform-aws-vpc.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_repository_webhook" "terraform-aws-vpc" {
  repository = github_repository.terraform-aws-vpc.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_vpc_pipeline_name}/resources/${github_repository.terraform-aws-vpc.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "terraform-aws-vpc-pr" {
  repository = github_repository.terraform-aws-vpc.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_vpc_pipeline_name}/resources/${github_repository.terraform-aws-vpc.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}
