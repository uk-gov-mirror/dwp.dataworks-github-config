resource "github_repository" "terraform_aws_dataworks_common" {
  name        = "terraform-aws-dataworks-common"
  description = "A Terraform module to house common configuration for the DWP DataWorks team."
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

resource "github_team_repository" "terraform_aws_dataworks_common_dataworks" {
  repository = github_repository.terraform_aws_dataworks_common.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform_aws_dataworks_common-admin" {
  repository = github_repository.terraform_aws_dataworks_common.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform_aws_dataworks_common_master" {
  pattern        = github_repository.terraform_aws_dataworks_common.default_branch
  repository_id  = github_repository.terraform_aws_dataworks_common.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "terraform_aws_dataworks_common_" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform_aws_dataworks_common.name
}

