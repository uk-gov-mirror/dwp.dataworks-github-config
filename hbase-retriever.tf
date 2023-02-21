resource "github_repository" "hbase-retriever" {
  name        = "hbase-retriever"
  description = "Retrieves records from HBase"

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

resource "github_team_repository" "hbase-retriever-dataworks" {
  repository = github_repository.hbase-retriever.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "hbase-retriever-admin" {
  repository = github_repository.hbase-retriever.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "hbase-retriever-master" {
  pattern        = github_repository.hbase-retriever.default_branch
  repository_id  = github_repository.hbase-retriever.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "hbase-retriever" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.hbase-retriever.name
}

resource "github_actions_secret" "hbase-retriever_dockerhubpassword" {
  repository      = github_repository.hbase-retriever.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "hbase-retriever_dockerhub_username" {
  repository      = github_repository.hbase-retriever.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "hbase-retriever_snyk_token" {
  repository      = github_repository.hbase-retriever.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}