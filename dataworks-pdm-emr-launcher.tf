resource "github_repository" "dataworks_pdm_emr_launcher" {
  name        = "dataworks-pdm-emr-launcher"
  description = "Lambda based PDM EMR Cluster launcher"
  auto_init   = true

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

resource "github_team_repository" "dataworks_pdm_emr_launcher_dataworks" {
  repository = github_repository.dataworks_pdm_emr_launcher.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "dataworks_pdm_emr_launcher-admin" {
  repository = github_repository.dataworks_pdm_emr_launcher.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "dataworks_pdm_emr_launcher_master" {
  pattern        = github_repository.dataworks_pdm_emr_launcher.default_branch
  repository_id  = github_repository.dataworks_pdm_emr_launcher.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
    # The contexts line should only be kept for Terraform repos.
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "dataworks_pdm_emr_launcher" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.dataworks_pdm_emr_launcher.name
}

resource "github_actions_secret" "dataworks_pdm_emr_launcher_github_email" {
  repository      = github_repository.dataworks_pdm_emr_launcher.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "dataworks_pdm_emr_launcher_github_username" {
  repository      = github_repository.dataworks_pdm_emr_launcher.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "dataworks_pdm_emr_launcher_github_token" {
  repository      = github_repository.dataworks_pdm_emr_launcher.name
  secret_name     = "CI_GITHUB_TOKEN"
  plaintext_value = var.github_token
}

