output "gitlab_project_id" {
  description = "Immutable numeric ID of the GitLab project, as a string. Matches the project_id claim in the project's CI ID tokens."
  value       = gitlab_project.this.id
}

output "gitlab_project_path_with_namespace" {
  description = "Full path of the GitLab project, e.g. 'reifnir-public-projects/iac/dns'. Matches the project_path claim in the project's CI ID tokens."
  value       = gitlab_project.this.path_with_namespace
}

output "gitlab_default_branch" {
  description = "Default branch of the GitLab project."
  value       = gitlab_project.this.default_branch
}

output "gitlab_ci_id_token_sub_claim_components" {
  description = "Ordered components GitLab uses to build the sub claim of the project's CI ID tokens."
  value       = gitlab_project.this.ci_id_token_sub_claim_components
}
