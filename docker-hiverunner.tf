resource "github_repository" "docker_hiverunner" {
  name        = "docker-hiverunner"
  description = "This repo holds the docker container for testing Physical Data Model (PDM)"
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

  template {
    owner      = var.github_organization
    repository = "dataworks-repo-template-docker"
  }
}

resource "github_team_repository" "docker_hiverunner_dataworks" {
  repository = github_repository.docker_hiverunner.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker_hiverunner-admin" {
  repository = github_repository.docker_hiverunner.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker_hiverunner_master" {
  pattern        = github_repository.docker_hiverunner.default_branch
  repository_id  = github_repository.docker_hiverunner.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker_hiverunner" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker_hiverunner.name
}

resource "null_resource" "docker_hiverunner" {
  triggers = {
    repo = github_repository.docker_hiverunner.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.docker_hiverunner.name} '${github_repository.docker_hiverunner.description}' ${github_repository.docker_hiverunner.template[0].repository}"
  }
}

resource "github_actions_secret" "docker_hiverunner_dockerhub_password" {
  repository      = github_repository.docker_hiverunner.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "docker_hiverunner_dockerhub_username" {
  repository      = github_repository.docker_hiverunner.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "docker_hiverunner_snyk_token" {
  repository      = github_repository.docker_hiverunner.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

