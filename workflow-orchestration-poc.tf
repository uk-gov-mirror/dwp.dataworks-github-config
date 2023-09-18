resource "github_repository" "workflow_orchestration_poc" {
  name        = "workflow-orchestration-poc"
  description = "Proof of concept for Workflow Orchestration"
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
    repository = "dataworks-repo-template-terraform"
  }
}

resource "github_team_repository" "workflow_orchestration_poc_dataworks" {
  repository = github_repository.workflow_orchestration_poc.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "workflow_orchestration_poc-admin" {
  repository = github_repository.workflow_orchestration_poc.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "workflow_orchestration_poc_master" {
  pattern        = github_repository.workflow_orchestration_poc.default_branch
  repository_id  = github_repository.workflow_orchestration_poc.node_id
  enforce_admins = true

  required_status_checks {
    strict   = true
    contexts = ["concourse-ci/status"]
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "workflow_orchestration_poc" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.workflow_orchestration_poc.name
}

resource "null_resource" "workflow_orchestration_poc" {
  triggers = {
    repo = github_repository.workflow_orchestration_poc.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.workflow_orchestration_poc.name} '${github_repository.workflow_orchestration_poc.description}' ${github_repository.workflow_orchestration_poc.template.0.repository}"
  }
}

resource "github_repository_webhook" "workflow_orchestration_poc" {
  repository = github_repository.workflow_orchestration_poc.name
  events     = ["push"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${github_repository.workflow_orchestration_poc.name}/resources/${github_repository.workflow_orchestration_poc.name}/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}

resource "github_repository_webhook" "workflow_orchestration_poc_pr" {
  repository = github_repository.workflow_orchestration_poc.name
  events     = ["pull_request"]

  configuration {
    url          = "https://${var.aws_concourse_domain_name}/api/v1/teams/${var.aws_concourse_team}/pipelines/${github_repository.workflow_orchestration_poc.name}/resources/${github_repository.workflow_orchestration_poc.name}-pr/check/webhook?webhook_token=${var.github_webhook_token}"
    content_type = "form"
  }
}
