resource "github_repository" "docker_poc_gha_ecr" {
  name        = "docker-poc-gha-ecr"
  description = "A proof of concept repository for building a docker image in GHA and pushing to ECR with secure STS credentials"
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

resource "github_team_repository" "docker_poc_gha_ecr_dataworks" {
  repository = github_repository.docker_poc_gha_ecr.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker_poc_gha_ecr-admin" {
  repository = github_repository.docker_poc_gha_ecr.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker_poc_gha_ecr_master" {
  pattern        = github_repository.docker_poc_gha_ecr.default_branch
  repository_id  = github_repository.docker_poc_gha_ecr.node_id
  enforce_admins = false

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker_poc_gha_ecr" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker_poc_gha_ecr.name
}

resource "null_resource" "docker_poc_gha_ecr" {
  triggers = {
    repo = github_repository.docker_poc_gha_ecr.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.docker_poc_gha_ecr.name} '${github_repository.docker_poc_gha_ecr.description}' ${github_repository.docker_poc_gha_ecr.template.0.repository}"
  }
}

resource "github_actions_secret" "dev_ecr_temp_access_key_id" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "DEV_AWS_ECR_TEMP_ACCESS_KEY_ID"
  plaintext_value = var.gha_dev_ecr.access_key_id
}

resource "github_actions_secret" "dev_ecr_temp_access_secret_key" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "DEV_AWS_ECR_TEMP_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_dev_ecr.secret_access_key
}

resource "github_actions_secret" "dev_ecr_temp_access_session_token" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "DEV_AWS_ECR_TEMP_SESSION_TOKEN"
  plaintext_value = var.gha_dev_ecr.session_token
}

resource "github_actions_secret" "dev_aws_account" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "DEV_AWS_ACCOUNT"
  plaintext_value = var.gha_dev_ecr.account
}

resource "github_actions_secret" "ecr_temp_access_key_id" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "AWS_ECR_TEMP_ACCESS_KEY_ID"
  plaintext_value = var.gha_ecr.access_key_id
}

resource "github_actions_secret" "ecr_temp_access_secret_key" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "AWS_ECR_TEMP_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_ecr.secret_access_key
}

resource "github_actions_secret" "ecr_temp_access_session_token" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "AWS_ECR_TEMP_SESSION_TOKEN"
  plaintext_value = var.gha_ecr.session_token
}

resource "github_actions_secret" "aws_account" {
  repository      = github_repository.docker_poc_gha_ecr.name
  secret_name     = "AWS_ACCOUNT"
  plaintext_value = var.gha_ecr.account
}


