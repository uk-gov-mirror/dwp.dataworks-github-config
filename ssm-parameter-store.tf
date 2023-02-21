resource "github_repository" "ssm-parameter-store" {
  name        = "ssm-parameter-store"
  description = "Private data stored in SSM's parameter store"
  auto_init   = true

  allow_merge_commit     = false
  delete_branch_on_merge = true
  default_branch         = "master"
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "ssm-parameter-store-dataworks" {
  repository = github_repository.ssm-parameter-store.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "ssm-parameter-store-admin" {
  repository = github_repository.ssm-parameter-store.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "ssm-parameter-store-master" {
  pattern        = github_repository.ssm-parameter-store.default_branch
  repository_id  = github_repository.ssm-parameter-store.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "ssm-parameter-store" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.ssm-parameter-store.name
}

