resource "github_repository" "ucfs_claimant_api_mysql_interface" {
  name        = "ucfs-claimant-api-mysql-interface"
  description = "AWS lambda to provide an interface with the UCFS Claimant API database."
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
    repository = "dataworks-repo-template"
  }
}

resource "github_team_repository" "ucfs_claimant_api_mysql_interface_dataworks" {
  repository = github_repository.ucfs_claimant_api_mysql_interface.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "ucfs_claimant_api_mysql_interface-admin" {
  repository = github_repository.ucfs_claimant_api_mysql_interface.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "ucfs_claimant_api_mysql_interface_master" {
  pattern        = github_repository.ucfs_claimant_api_mysql_interface.default_branch
  repository_id  = github_repository.ucfs_claimant_api_mysql_interface.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "ucfs_claimant_api_mysql_interface" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.ucfs_claimant_api_mysql_interface.name
}

resource "null_resource" "ucfs_claimant_api_mysql_interface" {
  triggers = {
    repo = github_repository.ucfs_claimant_api_mysql_interface.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.ucfs_claimant_api_mysql_interface.name} '${github_repository.ucfs_claimant_api_mysql_interface.description}' ${github_repository.ucfs_claimant_api_mysql_interface.template.0.repository}"
  }
}

resource "github_actions_secret" "ucfs_claimant_api_mysql_interface_github_email" {
  repository      = github_repository.ucfs_claimant_api_mysql_interface.name
  secret_name     = "CI_GITHUB_EMAIL"
  plaintext_value = var.github_email
}

resource "github_actions_secret" "ucfs_claimant_api_mysql_interface_github_username" {
  repository      = github_repository.ucfs_claimant_api_mysql_interface.name
  secret_name     = "CI_GITHUB_USERNAME"
  plaintext_value = var.github_username
}
