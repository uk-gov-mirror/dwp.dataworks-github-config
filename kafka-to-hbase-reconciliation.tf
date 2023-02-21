resource "github_repository" "kafka_to_hbase_reconciliation" {
  name        = "kafka-to-hbase-reconciliation"
  description = "Reconciliation to confirm that messages written from Kafka have been successfully written to HBase"
  auto_init   = true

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

resource "github_team_repository" "kafka_to_hbase_reconciliation_dataworks" {
  repository = github_repository.kafka_to_hbase_reconciliation.name
  team_id    = github_team.dataworks.id
  permission = "push"
}

resource "github_team_repository" "kafka_to_hbase_reconciliation-admin" {
  repository = github_repository.kafka_to_hbase_reconciliation.name
  team_id    = local.admin_team
  permission = "admin"
}

resource "github_branch_protection" "kafka_to_hbase_reconciliation_master" {
  pattern        = github_repository.kafka_to_hbase_reconciliation.default_branch
  repository_id  = github_repository.kafka_to_hbase_reconciliation.node_id
  enforce_admins = true

  required_status_checks {
    strict = true
  }

  required_pull_request_reviews {
    dismiss_stale_reviews      = true
    require_code_owner_reviews = true
  }
}

resource "github_issue_label" "kafka_to_hbase_reconciliation" {
  for_each   = { for common_label in local.common_labels : common_label.name => common_label }
  color      = each.value.colour
  name       = each.value.name
  repository = github_repository.kafka_to_hbase_reconciliation.name
}

resource "null_resource" "kafka_to_hbase_reconciliation" {
  triggers = {
    repo = github_repository.kafka_to_hbase_reconciliation.name
  }
  provisioner "local-exec" {
    command = "./initial-commit.sh ${github_repository.kafka_to_hbase_reconciliation.name} '${github_repository.kafka_to_hbase_reconciliation.description}' ${github_repository.kafka_to_hbase_reconciliation.template[0].repository}"
  }
}

resource "github_actions_secret" "kafka_to_hbase_reconciliation_dockerhub_password" {
  repository      = github_repository.kafka_to_hbase_reconciliation.name
  secret_name     = "DOCKERHUB_PASSWORD"
  plaintext_value = var.dockerhub_password
}

resource "github_actions_secret" "kafka_to_hbase_reconciliation_dockerhub_username" {
  repository      = github_repository.kafka_to_hbase_reconciliation.name
  secret_name     = "DOCKERHUB_USERNAME"
  plaintext_value = var.dockerhub_username
}

resource "github_actions_secret" "kafka_to_hbase_reconciliation_snyk_token" {
  repository      = github_repository.kafka_to_hbase_reconciliation.name
  secret_name     = "SNYK_TOKEN"
  plaintext_value = var.snyk_token
}

