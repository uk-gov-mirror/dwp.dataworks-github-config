resource "github_repository" "all-terra-tools-docker" {
  name        = "all-terra-tools-docker"
  description = "A Runner build for use in CI/CD Pipelines for Terraform and Terragrunt Pipelines"
  auto_init   = false

  allow_merge_commit     = false
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = concat(local.common_topics, local.aws_topics)

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      branches,
    ]
  }

  template {
    owner      = var.github_organization
    repository = "dataworks-repo-template"
  }
}

resource "github_team_repository" "all-terra-tools-docker-dataworks" {
  repository = github_repository.all-terra-tools-docker.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "all-terra-tools-docker-admin" {
  repository = github_repository.all-terra-tools-docker.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "all-terra-tools-docker-main" {
  pattern        = github_repository.all-terra-tools-docker.default_branch
  repository_id  = github_repository.all-terra-tools-docker.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "all-terra-tools-docker" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.all-terra-tools-docker.name
}

resource "null_resource" "all-terra-tools-docker" {
  triggers = {
    repo = github_repository.all-terra-tools-docker.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.all-terra-tools-docker.name} '${github_repository.all-terra-tools-docker.description}' ${github_repository.all-terra-tools-docker.template.0.repository}"
  }
}
