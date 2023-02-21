resource "github_repository" "jmx_exporter" {
  name        = "jmx-exporter"
  description = "A process for exposing JMX Beans via HTTP for Prometheus consumption."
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
    repository = "dataworks-repo-template-docker"
  }
}

resource "github_team_repository" "jmx_exporter_dataworks" {
  repository = github_repository.jmx_exporter.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "jmx_exporter-admin" {
  repository = github_repository.jmx_exporter.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "jmx_exporter_master" {
  pattern        = github_repository.jmx_exporter.default_branch
  repository_id  = github_repository.jmx_exporter.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "jmx_exporter" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.jmx_exporter.name
}

resource "null_resource" "jmx_exporter" {
  triggers = {
    repo = github_repository.jmx_exporter.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.jmx_exporter.name} '${github_repository.jmx_exporter.description}' ${github_repository.jmx_exporter.template.0.repository}"
  }
}

resource "github_actions_secret" "jmx_exporter_dockerhub_password" {
  repository      = github_repository.jmx_exporter.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "jmx_exporter_dockerhub_username" {
  repository      = github_repository.jmx_exporter.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "jmx_exporter_snyk_token" {
  repository      = github_repository.jmx_exporter.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}
