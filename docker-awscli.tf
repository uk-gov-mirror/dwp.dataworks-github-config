resource "github_repository" "docker_awscli" {
  name                   = "docker-awscli"
  description            = "Docker container for awscli. Includes a file to source at `/assumerole`, see Readme for more."
  auto_init              = true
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

resource "github_team_repository" "docker_awscli_dataworks" {
  repository = github_repository.docker_awscli.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker_awscli-admin" {
  repository = github_repository.docker_awscli.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker_awscli_master" {
  pattern        = github_repository.docker_awscli.default_branch
  repository_id  = github_repository.docker_awscli.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker_awscli" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker_awscli.name
}

resource "null_resource" "docker_awscli" {
  triggers = {
    repo = github_repository.docker_awscli.name
  }

  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.docker_awscli.name}"
  }
}

resource "github_actions_secret" "docker_awscli_dockerhub_password" {
  repository      = github_repository.docker_awscli.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "docker_awscli_dockerhub_username" {
  repository      = github_repository.docker_awscli.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "docker_awscli_snyk_token" {
  repository      = github_repository.docker_awscli.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

