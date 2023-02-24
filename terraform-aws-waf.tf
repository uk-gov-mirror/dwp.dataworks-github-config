locals {
  terraform_aws_waf_pipeline_name = "terraform-aws-waf"
}

resource "github_repository" "terraform_aws_waf" {
  name        = "terraform-aws-waf"
  description = "A Terraform module to create an AWS Classic Regional WAF with consistent features"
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
    repository = "dataworks-repo-template"
  }
}

resource "github_team_repository" "terraform_aws_waf" {
  repository = github_repository.terraform_aws_waf.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform_aws_waf-admin" {
  repository = github_repository.terraform_aws_waf.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform_aws_waf_master" {
  pattern        = github_repository.terraform_aws_waf.default_branch
  repository_id  = github_repository.terraform_aws_waf.node_id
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

resource "github_branch_protection" "terraform-aws-waf-test" {
  repository_id  = github_repository.terraform_aws_waf.node_id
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


resource "github_issue_label" "terraform_aws_waf" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform_aws_waf.name
}

resource "github_repository_webhook" "terraform_aws_waf" {
  repository = github_repository.terraform_aws_waf.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_waf_pipeline_name}/resources/${github_repository.terraform_aws_waf.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "terraform_aws_waf_pr" {
  repository = github_repository.terraform_aws_waf.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${local.terraform_aws_waf_pipeline_name}/resources/${github_repository.terraform_aws_waf.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "null_resource" "terraform_aws_waf" {
  triggers = {
    repo = github_repository.terraform_aws_waf.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.terraform_aws_waf.name} '${github_repository.terraform_aws_waf.description}' ${github_repository.terraform_aws_waf.template.0.repository}"
  }
}
