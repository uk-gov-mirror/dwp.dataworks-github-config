resource "github_repository" "dataworks_hbase_import" {
  name        = "dataworks-hbase-import"
  description = "HBASE Import Flow"
  auto_init   = false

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

  template {
    owner      = var.github_organization
    repository = "dataworks-repo-template-terraform"
  }
}

resource "github_team_repository" "dataworks_hbase_import" {
  repository = github_repository.dataworks_hbase_import.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_hbase_import-admin" {
  repository = github_repository.dataworks_hbase_import.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_hbase_import_master" {
  pattern        = github_repository.dataworks_hbase_import.default_branch
  repository_id  = github_repository.dataworks_hbase_import.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_hbase_import" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_hbase_import.name
}
