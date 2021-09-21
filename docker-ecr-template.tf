resource "github_repository" "docker_ecr_template" {
  name                   = "docker-ecr-template"
  description            = "Template Docker build to ECR repository for DataWorks GitHub"
  auto_init              = true
  is_template            = true
  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true
  }

  template {
    owner      = var.github_organization
    repository = "dataworks-repo-template"
  }
}

resource "github_team_repository" "docker_ecr_template_dataworks" {
  repository = github_repository.docker_ecr_template.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker_ecr_template-admin" {
  repository = github_repository.docker_ecr_template.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker_ecr_template_master" {
  branch         = github_repository.docker_ecr_template.default_branch
  repository     = github_repository.docker_ecr_template.name
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker_ecr_template" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker_ecr_template.name
}

resource "github_actions_secret" "docker_ecr_template_snyk_token" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_actions_secret" "docker_ecr_template_github_email" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "docker_ecr_template_github_username" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "dev_docker_ecr_template_access_key_id" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "DEV_AWS_DOCKER_ECR_TEMPLATE_ACCESS_KEY_ID"
  plaintext_value = var.gha_dev_docker_ecr_template.access_key_id
}

resource "github_actions_secret" "dev_docker_ecr_template_access_secret_key" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "DEV_AWS_DOCKER_ECR_TEMPLATE_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_dev_docker_ecr_template.secret_access_key
}

resource "github_actions_secret" "dev_docker_ecr_template_access_session_token" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "DEV_AWS_DOCKER_ECR_TEMPLATE_SESSION_TOKEN"
  plaintext_value = var.gha_dev_docker_ecr_template.session_token
}

resource "github_actions_secret" "dev_docker_ecr_template_aws_account" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "DEV_AWS_ACCOUNT"
  plaintext_value = var.gha_dev_docker_ecr_template.account
}

resource "github_actions_secret" "docker_ecr_template_access_key_id" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "AWS_DOCKER_ECR_TEMPLATE_ACCESS_KEY_ID"
  plaintext_value = var.gha_docker_ecr_template.access_key_id
}

resource "github_actions_secret" "docker_ecr_template_access_secret_key" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "AWS_DOCKER_ECR_TEMPLATE_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_docker_ecr_template.secret_access_key
}

resource "github_actions_secret" "docker_ecr_template_access_session_token" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "AWS_DOCKER_ECR_TEMPLATE_SESSION_TOKEN"
  plaintext_value = var.gha_docker_ecr_template.session_token
}

resource "github_actions_secret" "docker_ecr_template_aws_account" {
  repository      = github_repository.docker_ecr_template.name
  secret_name     = "AWS_ACCOUNT"
  plaintext_value = var.gha_docker_ecr_template.account
}
