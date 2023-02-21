resource "github_repository" "docker-spark-gpg" {
  name        = "docker-spark-gpg"
  description = "Docker Alpine image with Spark, Python, Java and gpg. Used for local dev environment."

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

resource "github_team_repository" "docker-spark-gpg-dataworks" {
  repository = github_repository.docker-spark-gpg.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker-spark-gpg-admin" {
  repository = github_repository.docker-spark-gpg.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker-spark-gpg-master" {
  pattern        = github_repository.docker-spark-gpg.default_branch
  repository_id  = github_repository.docker-spark-gpg.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker-spark-gpg" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker-spark-gpg.name
}

