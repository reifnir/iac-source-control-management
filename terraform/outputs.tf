# Read through terraform_remote_state by the aws-automation-identity project.
# See automation-access.tf.

output "automation_projects" {
  description = "Every managed GitLab project, keyed by its full path (the project_path claim in CI ID tokens). Each entry has the immutable project_id, default_branch, the ci_id_token_sub_claim_components the sub claim is built from, visibility, and its automation_access list of AWS account names."
  value       = local.automation_projects
}

output "account_project_ids" {
  description = "AWS account name => projects granted automation access to that account, as full path => project ID. An account absent from this map grants no project access."
  value = {
    for account in local.automation_accounts : account => {
      for path, project in local.automation_projects : path => project.project_id
      if contains(project.automation_access, account)
    }
  }

  precondition {
    condition     = !contains(local.automation_accounts, "*")
    error_message = "automation-access must name accounts explicitly; '*' is not supported."
  }
}
