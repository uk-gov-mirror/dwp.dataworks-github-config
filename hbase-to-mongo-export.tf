resource "github_repository" "hbase-to-mongo-export" {
  name        = "hbase-to-mongo-export"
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

resource "github_team_repository" "hbase-to-mongo-export-dataworks" {
  repository = github_repository.hbase-to-mongo-export.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "hbase-to-mongo-export-admin" {
  repository = github_repository.hbase-to-mongo-export.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "hbase-to-mongo-export-master" {
  pattern        = github_repository.hbase-to-mongo-export.default_branch
  repository_id  = github_repository.hbase-to-mongo-export.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "hbase-to-mongo-export" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.hbase-to-mongo-export.name
}

