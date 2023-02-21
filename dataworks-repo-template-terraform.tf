resource "github_repository" "dataworks_repo_template_terraform" {
  name                   = "dataworks-repo-template-terraform"
  description            = "Template Terraform repository for DataWorks GitHub"
  auto_init              = true
  is_template            = true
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
}

resource "github_team_repository" "dataworks_repo_template_terraform_dataworks" {
  repository = github_repository.dataworks_repo_template_terraform.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_repo_template_terraform-admin" {
  repository = github_repository.dataworks_repo_template_terraform.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_repo_template_terraform_master" {
  pattern        = github_repository.dataworks_repo_template_terraform.default_branch
  repository_id  = github_repository.dataworks_repo_template_terraform.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_repo_template_terraform" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_repo_template_terraform.name
}

resource "github_repository_webhook" "dataworks_repo_template_terraform" {
  repository = github_repository.dataworks_repo_template_terraform.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/repo-template-terraform/resources/${github_repository.dataworks_repo_template_terraform.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "dataworks_repo_template_terraform_pr" {
  repository = github_repository.dataworks_repo_template_terraform.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/repo-template-terraform/resources/${github_repository.dataworks_repo_template_terraform.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

