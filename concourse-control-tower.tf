resource "github_repository" "concourse-control-tower" {
  name        = "concourse-control-tower"
  description = ""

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

resource "github_team_repository" "concourse-control-tower-dataworks" {
  repository = github_repository.concourse-control-tower.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "concourse-control-tower-admin" {
  repository = github_repository.concourse-control-tower.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "concourse-control-tower-master" {
  pattern        = github_repository.concourse-control-tower.default_branch
  repository_id  = github_repository.concourse-control-tower.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "concourse-control-tower" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.concourse-control-tower.name
}

