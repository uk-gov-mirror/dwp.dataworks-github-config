resource "github_repository" "docker_ecr_ap_training_image" {
  name        = "docker-ecr-ap-training-image"
  description = "Repo for the sagemaker training image"
  auto_init   = false

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = local.common_topics

  lifecycle {
    prevent_destroy = true
  }

  template {
    owner      = var.github_organization
    repository = "docker-ecr-template"
  }
}

resource "github_team_repository" "docker_ecr_ap_training_image_dataworks" {
  repository = github_repository.docker_ecr_ap_training_image.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "docker_ecr_ap_training_image-admin" {
  repository = github_repository.docker_ecr_ap_training_image.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "docker_ecr_ap_training_image_master" {
  branch         = github_repository.docker_ecr_ap_training_image.default_branch
  repository     = github_repository.docker_ecr_ap_training_image.name
  enforce_admins = false

  required_status_checks {
    strict   = true
    contexts = ["docker-build-and-scan"]
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "docker_ecr_ap_training_image" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.docker_ecr_ap_training_image.name
}

resource "null_resource" "docker_ecr_ap_training_image" {
  triggers = {
    repo = github_repository.docker_ecr_ap_training_image.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.docker_ecr_ap_training_image.name} '${github_repository.docker_ecr_ap_training_image.description}' ${github_repository.docker_ecr_ap_training_image.template.0.repository}"
  }
}

resource "github_actions_secret" "docker_ecr_ap_training_image_snyk_token" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

resource "github_actions_secret" "docker_ecr_ap_training_image_github_email" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "docker_ecr_ap_training_image_github_username" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}

resource "github_actions_secret" "docker_ecr_ap_training_image_github_token" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "CI_GITHUB_TOKEN"
  plaintext_value = var.github_token
}
resource "github_actions_secret" "dev_docker_ecr_ap_training_image_access_key_id" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "DEV_ECR_AWS_ACCESS_KEY_ID"
  plaintext_value = var.gha_dev_ecr.access_key_id
}

resource "github_actions_secret" "dev_docker_ecr_ap_training_image_access_secret_key" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "DEV_ECR_AWS_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_dev_ecr.secret_access_key
}

resource "github_actions_secret" "dev_docker_ecr_ap_training_image_access_session_token" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "DEV_ECR_AWS_SESSION_TOKEN"
  plaintext_value = var.gha_dev_ecr.session_token
}

resource "github_actions_secret" "dev_docker_ecr_ap_training_image_aws_account" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "DEV_ECR_AWS_ACCOUNT"
  plaintext_value = var.gha_dev_ecr.account
}

resource "github_actions_secret" "docker_ecr_ap_training_image_access_key_id" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "ECR_AWS_ACCESS_KEY_ID"
  plaintext_value = var.gha_ecr.access_key_id
}

resource "github_actions_secret" "docker_ecr_ap_training_image_access_secret_key" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "ECR_AWS_SECRET_ACCESS_KEY"
  plaintext_value = var.gha_ecr.secret_access_key
}

resource "github_actions_secret" "docker_ecr_ap_training_image_access_session_token" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "ECR_AWS_SESSION_TOKEN"
  plaintext_value = var.gha_ecr.session_token
}

resource "github_actions_secret" "docker_ecr_ap_training_image_aws_account" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "ECR_AWS_ACCOUNT"
  plaintext_value = var.gha_ecr.account
}

resource "github_actions_secret" "docker_ecr_ap_training_image_requirements" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "ECR_REQUIREMENTS"
  plaintext_value = var.docker_ecr_ap_training_image_gha_requirements
}

resource "github_actions_secret" "docker_ecr_ap_training_image_dockerfile" {
  repository      = github_repository.docker_ecr_ap_training_image.name
  secret_name     = "ECR_DOCKERFILE"
  plaintext_value = var.docker_ecr_ap_training_image_gha_dockerfile
}