resource "github_repository" "analytical_dataset_generation_exporter" {
  name        = "analytical-dataset-generation-exporter"
  description = "Custom spark metric exporter for the Analytical Dataset Generator"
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

resource "github_team_repository" "analytical_dataset_generation_exporter_dataworks" {
  repository = github_repository.analytical_dataset_generation_exporter.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "analytical_dataset_generation_exporter-admin" {
  repository = github_repository.analytical_dataset_generation_exporter.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "analytical_dataset_generation_exporter_master" {
  pattern        = github_repository.analytical_dataset_generation_exporter.default_branch
  repository_id  = github_repository.analytical_dataset_generation_exporter.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "analytical_dataset_generation_exporter" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.analytical_dataset_generation_exporter.name
}

resource "null_resource" "analytical_dataset_generation_exporter" {
  triggers = {
    repo = github_repository.analytical_dataset_generation_exporter.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.analytical_dataset_generation_exporter.name} '${github_repository.analytical_dataset_generation_exporter.description}' ${github_repository.analytical_dataset_generation_exporter.template[0].repository}"
  }
}

