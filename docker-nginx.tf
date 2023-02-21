resource "github_repository" "docker_nginx_s3" {
  name        = "docker-nginx-s3"
  description = "Docker container for nginx that retrieves config from S3 location on launch. Container images published to https://hub.docker.com/r/dwpdigital/nginx."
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

resource "github_team_repository" "docker_nginx_s3_dataworks" {
  repository = github_repository.docker_nginx_s3.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker_nginx_s3-admin" {
  repository = github_repository.docker_nginx_s3.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker_nginx_s3_dataworks" {
  pattern        = github_repository.docker_nginx_s3.default_branch
  repository_id  = github_repository.docker_nginx_s3.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker_nginx_s3" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker_nginx_s3.name
}

resource "null_resource" "docker_nginx_s3" {
  triggers = {
    repo = github_repository.docker_nginx_s3.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.docker_nginx_s3.name} '${github_repository.docker_nginx_s3.description}' ${github_repository.docker_nginx_s3.template[0].repository}"
  }
}

resource "github_actions_secret" "docker_nginx_s3_dockerhub_password" {
  repository      = github_repository.docker_nginx_s3.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "docker_nginx_s3_dockerhub_username" {
  repository      = github_repository.docker_nginx_s3.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "docker_nginx_s3_snyk_token" {
  repository      = github_repository.docker_nginx_s3.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

