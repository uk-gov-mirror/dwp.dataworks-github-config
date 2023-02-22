resource "github_repository" "terraform-aws-emr-cluster" {
  name        = "terraform-aws-emr-cluster"
  description = "A Terraform module to create an Amazon Web Services (AWS) Elastic MapReduce (EMR) cluster."

  allow_merge_commit     = false
  delete_branch_on_merge = true
  default_branch         = "develop"
  has_issues             = true
  topics                 = concat(local.common_topics, local.aws_topics)

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "terraform-aws-emr-cluster-dataworks" {
  repository = github_repository.terraform-aws-emr-cluster.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "terraform-aws-emr-cluster-admin" {
  repository = github_repository.terraform-aws-emr-cluster.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "terraform-aws-emr-cluster-master" {
  pattern        = github_repository.terraform-aws-emr-cluster.default_branch
  repository_id  = github_repository.terraform-aws-emr-cluster.node_id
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

resource "github_issue_label" "terraform-aws-emr-cluster" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.terraform-aws-emr-cluster.name
}

