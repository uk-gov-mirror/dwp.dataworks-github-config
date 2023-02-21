resource "github_repository" "uc-historic-data-importer" {
  name        = "uc-historic-data-importer"
  description = "Import UC mongo backup into hbase."

  allow_merge_commit     = false
  delete_branch_on_merge = true
  auto_init              = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }
}

resource "github_team_repository" "uc-historic-data-importer-dataworks" {
  repository = github_repository.uc-historic-data-importer.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "uc-historic-data-importer-admin" {
  repository = github_repository.uc-historic-data-importer.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "uc-historic-data-importer-master" {
  pattern        = github_repository.uc-historic-data-importer.default_branch
  repository_id  = github_repository.uc-historic-data-importer.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "uc-historic-data-importer" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.uc-historic-data-importer.name
}

resource "github_actions_secret" "uc-historic-data-importer_dockerhubpassword" {
  repository      = github_repository.uc-historic-data-importer.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "uc-historic-data-importer_dockerhub_username" {
  repository      = github_repository.uc-historic-data-importer.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "uc-historic-data-importer_snyk_token" {
  repository      = github_repository.uc-historic-data-importer.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}
