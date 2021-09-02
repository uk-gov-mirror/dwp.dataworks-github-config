resource "github_repository" "analytical_platform_base_image" {
  name             = "analytical-platform-base-image"
  description      = "Base Image for AP"
  auto_init        = false

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true
  }

  template {
    owner = var.github_organization
    repository = "dataworks-repo-template-docker"
  }
}

resource "github_team_repository" "analytical_platform_base_image_dataworks" {
  repository = github_repository.analytical_platform_base_image.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_branch_protection" "analytical_platform_base_image_master" {
  branch         = github_repository.analytical_platform_base_image.default_branch
  repository     = github_repository.analytical_platform_base_image.name
  enforce_admins = false

  required_status_checks {
    strict = true
    contexts = ["docker-build-and-scan"]
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "analytical_platform_base_image" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.analytical_platform_base_image.name
}

resource "null_resource" "analytical_platform_base_image" {
  triggers = {
    repo = github_repository.analytical_platform_base_image.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.analytical_platform_base_image.name} '${github_repository.analytical_platform_base_image.description}' ${github_repository.analytical_platform_base_image.template.0.repository}"
  }
}

resource "github_actions_secret" "analytical_platform_base_image_dockerhub_password" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "analytical_platform_base_image_dockerhub_username" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "analytical_platform_base_image_snyk_token" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_actions_secret" "analytical_platform_base_image_github_email" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "analytical_platform_base_image_github_username" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "analytical_platform_base_image_github_token" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "CI_GITHUB_TOKEN"
  plaintext_value = var.github_token
}

resource "github_actions_secret" "analytical_platform_base_image_access_key_id" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "ACTIONS_ACCESS_KEY_ID"
  plaintext_value = var.gha_ecr.access_key_id
}

resource "github_actions_secret" "analytical_platform_base_image_secret_access_key" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "ACTIONS_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_ecr.secret_access_key
}

resource "github_actions_secret" "analytical_platform_base_image_session_token" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "ACTIONS_SESSION_TOKEN"
  plaintext_value = var.gha_ecr.session_token
}

resource "github_actions_secret" "analytical_platform_base_image_aws_role_mgmt_dev" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "AWS_GHA_ROLE_MGMT_DEV"
  plaintext_value = "arn:aws:iam::${local.account["management-dev"]}:role/gha_ecr"
}

resource "github_actions_secret" "analytical_platform_base_image_aws_role_mgmt" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "AWS_GHA_ROLE_MGMT"
  plaintext_value = "arn:aws:iam::${local.account["management"]}:role/gha_ecr"
}

resource "github_actions_secret" "analytical_platform_base_image_aws_acc_mgmt_dev" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "AWS_GHA_ACC_MGMT_DEV"
  plaintext_value = "${local.account["management-dev"]}"
}

resource "github_actions_secret" "analytical_platform_base_image_aws_acc_mgmt" {
  repository      = github_repository.analytical_platform_base_image.name
  secret_name     = "AWS_GHA_ACC_MGMT"
  plaintext_value = "${local.account["management"]}"
}