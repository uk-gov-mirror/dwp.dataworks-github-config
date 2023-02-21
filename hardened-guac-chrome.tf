resource "github_repository" "hardened-guac-chrome" {
  name        = "hardened-guac-chrome"
  description = "The hardened Guacamole Chrome container"

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = local.common_topics
  auto_init              = true

  lifecycle {
    prevent_destroy = false

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "hardened-guac-chrome-dataworks" {
  repository = github_repository.hardened-guac-chrome.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "hardened-guac-chrome-admin" {
  repository = github_repository.hardened-guac-chrome.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "hardened-guac-chrome-master" {
  pattern        = github_repository.hardened-guac-chrome.default_branch
  repository_id  = github_repository.hardened-guac-chrome.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "hardened-guac-chrome" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.hardened-guac-chrome.name
}

